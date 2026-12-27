#include "fa/scene/time_of_day.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <mutex>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/vfx.h"
#include "fa/scene/weather.h"

namespace fa {

namespace {

namespace dm = det::f64;
constexpr double kPiD = dm::k::kPi;
constexpr double kDeg = kPiD / 180.0;

double wrap24(double h) {
    h -= 24.0 * std::floor(h / 24.0);
    return (h >= 0.0 && h < 24.0) ? h : 0.0;
}
double saturate_d(double x) { return x < 0.0 ? 0.0 : (x > 1.0 ? 1.0 : x); }
double smoothstep_d(double a, double b, double x) {
    const double t = saturate_d((x - a) / (b - a));
    return t * t * (3.0 - 2.0 * t);
}
double solar_declination_deg(double dayOfYear) { return -23.44 * dm::cos(2.0 * kPiD / 365.0 * (dayOfYear + 10.0)); }
double clamp_lat(double lat) { return lat < -89.9 ? -89.9 : (lat > 89.9 ? 89.9 : (lat == lat ? lat : 0.0)); }

// Unit vector from the ground to a body at declination `decl` and hour angle `ha` (degrees), seen from `lat`, in world space.
Vec3 body_direction(double lat, double decl, double ha, double northDeg, double& elevationDeg) {
    const double sl = dm::sin(lat * kDeg), cl = dm::cos(lat * kDeg);
    const double sd = dm::sin(decl * kDeg), cd = dm::cos(decl * kDeg);
    const double sh = dm::sin(ha * kDeg), ch = dm::cos(ha * kDeg);
    const double up = sl * sd + cl * cd * ch;
    const double east = -cd * sh;
    const double north = sd * cl - cd * sl * ch;
    const double sn = dm::sin(northDeg * kDeg), cn = dm::cos(northDeg * kDeg);
    // North is -Z turned by `northDeg` about +Y; east is +X turned the same way.
    const double x = east * cn + north * -sn;
    const double z = east * -sn + north * -cn;
    elevationDeg = dm::asin(up < -1.0 ? -1.0 : (up > 1.0 ? 1.0 : up)) / kDeg;
    return Vec3{float(x), float(up), float(z)};
}

Color mul_rgb(Color c, float r, float g, float b) { return Color{c.r * r, c.g * g, c.b * b, c.a}; }
Color mix(Color a, Color b, float t) {
    return Color{a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t};
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- evaluator --

SkyBodies evaluate_sky_bodies(const SkyInput& in) {
    const double lat = clamp_lat(in.latitude);
    const double hour = wrap24(in.hour);
    const double doy = std::isnan(in.dayOfYear) ? 1.0 : in.dayOfYear;
    SkyBodies out;
    const double decl = solar_declination_deg(doy);
    const double ha = 15.0 * (hour - 12.0);
    double sunElev = 0;
    out.sunDir = body_direction(lat, decl, ha, in.northDeg, sunElev);
    out.sunElevation = float(sunElev);

    // The moon: it is with the sun at the new moon and opposite it at the full moon (its hour angle gains 360 degrees a month), and
    // its declination swings between the sun's and the opposite one.
    double age = (doy - 1.0) + hour / 24.0;
    age -= kMoonMonthDays * std::floor(age / kMoonMonthDays);
    const double phaseAngle = 2.0 * kPiD * age / kMoonMonthDays;
    double moonElev = 0;
    out.moonDir =
        body_direction(lat, decl * dm::cos(phaseAngle), ha + 360.0 * age / kMoonMonthDays, in.northDeg, moonElev);
    out.moonElevation = float(moonElev);
    out.moonAge = float(age);
    out.moonPhase = float((1.0 - dm::cos(phaseAngle)) * 0.5);

    // Stars come out as the sun sinks into the twilight (all of them at 12 degrees below the horizon).
    const double t = saturate_d((-3.0 - sunElev) / 9.0);
    out.stars = float(t * t * (3.0 - 2.0 * t));
    return out;
}

Vec3 light_rotation_toward(Vec3 towardBody) {
    // The light travels from the body to the ground: along -towardBody. Transform.rotation turns -Z (Quat::from_euler_deg is
    // qy * qx * qz), which gives forward = (-cos(p) sin(yaw), sin(p), -cos(p) cos(yaw)).
    const double dx = -double(towardBody.x), dy = -double(towardBody.y), dz = -double(towardBody.z);
    const double len = std::sqrt(dx * dx + dy * dy + dz * dz);
    if (!(len > 1e-9)) return Vec3{-90, 0, 0};
    const double pitch = dm::asin(dy / len > 1.0 ? 1.0 : (dy / len < -1.0 ? -1.0 : dy / len)) / kDeg;
    const double yaw = (std::abs(dx) < 1e-9 && std::abs(dz) < 1e-9) ? 0.0 : dm::atan2(-dx, -dz) / kDeg;
    return Vec3{float(pitch), float(yaw), 0.0f};
}

bool sun_rise_set_hours(double latitude, double dayOfYear, double& sunrise, double& sunset) {
    const double lat = clamp_lat(latitude);
    const double decl = solar_declination_deg(dayOfYear);
    const double c = -dm::tan(lat * kDeg) * dm::tan(decl * kDeg);
    if (!(c > -1.0 && c < 1.0)) return false;
    const double h0 = dm::acos(c) / kDeg / 15.0;  // hours between sunrise and noon
    sunrise = 12.0 - h0;
    sunset = 12.0 + h0;
    return true;
}

TimeOfDayValues evaluate_time_of_day(const SkyInput& in, const DayCycleDoc* cycle, const OutdoorBase& base,
                                     bool skyTintsSun) {
    TimeOfDayValues v;
    v.sky = evaluate_sky_bodies(in);
    const double sunEl = v.sky.sunElevation, moonEl = v.sky.moonElevation;
    const float hour = float(wrap24(in.hour));

    // Built-in curves: they are what a day without a document looks like.
    const float sunFade = float(smoothstep_d(-4.0, 2.0, sunEl));  // the sun's light is gone just below the horizon
    v.sunIntensity = base.sunIntensity * sunFade;
    v.sunColor = base.sunColor;
    if (!skyTintsSun) {
        const float warm =
            float(1.0 - smoothstep_d(0.0, 20.0, sunEl));  // 1 at the horizon and below, 0 from 20 degrees up
        v.sunColor = mul_rgb(base.sunColor, 1.0f, 1.0f - 0.38f * warm, 1.0f - 0.62f * warm);
    }
    const float night = float(1.0 - smoothstep_d(-8.0, 0.0, sunEl));  // the moon only lights a night
    v.moonIntensity = base.moonIntensity * v.sky.moonPhase * float(smoothstep_d(-2.0, 6.0, moonEl)) * night;
    v.moonColor = mul_rgb(base.moonColor, 0.7f, 0.8f, 1.0f);
    const float day = float(smoothstep_d(-10.0, 5.0, sunEl));
    v.ambientLight = mix(mul_rgb(base.ambientLight, 0.18f, 0.2f, 0.35f), base.ambientLight, day);
    v.fogColor = mix(mul_rgb(base.fogColor, 0.12f, 0.14f, 0.22f), base.fogColor, day);
    v.skyStars = v.sky.stars;
    // The 2D scene tint: the authored tint by day, a dim blue one at night (2D visuals are not lit by the sun).
    v.tint2D = mix(mul_rgb(base.tint2D, 0.42f, 0.5f, 0.78f), base.tint2D, day);

    if (cycle) {
        if (!cycle->sunIntensity.empty()) v.sunIntensity = cycle->sunIntensity.eval(hour);
        if (!cycle->sunColor.empty()) v.sunColor = cycle->sunColor.eval(hour);
        if (!cycle->moonIntensity.empty()) v.moonIntensity = cycle->moonIntensity.eval(hour);
        if (!cycle->moonColor.empty()) v.moonColor = cycle->moonColor.eval(hour);
        if (!cycle->ambientLight.empty()) v.ambientLight = cycle->ambientLight.eval(hour);
        if (!cycle->fogColor.empty()) v.fogColor = cycle->fogColor.eval(hour);
        if (!cycle->tint2D.empty()) v.tint2D = cycle->tint2D.eval(hour);
        if (!cycle->skyStars.empty()) v.skyStars = cycle->skyStars.eval(hour);
        if (!cycle->fogDensity.empty()) v.fogDensity = cycle->fogDensity.eval(hour);
        if (!cycle->skyExposure.empty()) v.skyExposure = cycle->skyExposure.eval(hour);
        if (!cycle->cloudCoverage.empty()) v.cloudCoverage = cycle->cloudCoverage.eval(hour);
    }
    return v;
}

// --------------------------------------------------------------------------------------------------------- events --

std::vector<TimeOfDayEvent> time_of_day_events_between(double fromHour, double toHour, double dayOfYear,
                                                       double latitude, const DayCycleDoc* cycle) {
    std::vector<TimeOfDayEvent> out;
    if (!(toHour > fromHour) || !std::isfinite(fromHour) || !std::isfinite(toHour)) return out;
    const long long lastDay = (long long)std::floor(toHour / 24.0);
    const long long firstDay = std::max((long long)std::floor(fromHour / 24.0), lastDay - kTimeOfDayMaxDaysPerStep + 1);
    for (long long d = firstDay; d <= lastDay; ++d) {
        const double base = double(d) * 24.0;
        auto add = [&](TimeOfDayEventKind kind, double h, const std::string& name) {
            const double at = base + h;
            if (at > fromHour && at <= toHour) out.push_back(TimeOfDayEvent{kind, at, h, name});
        };
        for (int h = 0; h < 24; ++h) add(TimeOfDayEventKind::Hour, double(h), {});
        double sr = 0, ss = 0;
        if (sun_rise_set_hours(latitude, dayOfYear + double(d), sr, ss)) {
            add(TimeOfDayEventKind::Sunrise, sr, {});
            add(TimeOfDayEventKind::Sunset, ss, {});
        }
        if (cycle)
            for (const DayCycleEvent& e : cycle->events) add(TimeOfDayEventKind::Named, e.hour, e.name);
    }
    std::stable_sort(out.begin(), out.end(),
                     [](const TimeOfDayEvent& a, const TimeOfDayEvent& b) { return a.at < b.at; });
    return out;
}

// ------------------------------------------------------------------------------------------------------- document --

const std::vector<std::string>& daycycle_curve_names() {
    static const std::vector<std::string> names = {"sunIntensity",  "sunColor", "moonIntensity", "moonColor",
                                                   "ambientLight",  "fogColor", "fogDensity",    "skyExposure",
                                                   "cloudCoverage", "skyStars", "tint2D"};
    return names;
}

namespace {

const char* kDayCycleForm = "A day cycle is {\"version\": 1, \"curves\": {\"sunIntensity\": [[0, 0], [12, 1], [24, "
                            "0]]}, \"events\": [{\"hour\": 6, "
                            "\"name\": \"dawn\"}]}; the x axis of a curve is the hour 0..24.";

Error cycle_error(std::string_view source, const std::string& pointer, const std::string& message,
                  const std::string& hint) {
    return Error{std::format("{}: {}: {}", source, pointer.empty() ? "/" : pointer, message), hint};
}

}  // namespace

Result<std::shared_ptr<const DayCycleDoc>> parse_daycycle(const Json& json, std::string_view source) {
    if (!json.is_object()) return cycle_error(source, "", "a day cycle is a JSON object", kDayCycleForm);
    static const std::vector<std::string> topKeys = {"version", "curves", "events"};
    for (auto it = json.begin(); it != json.end(); ++it)
        if (std::find(topKeys.begin(), topKeys.end(), it.key()) == topKeys.end())
            return cycle_error(source, "/" + it.key(), std::format("unknown key '{}'", it.key()),
                               did_you_mean(it.key(), topKeys) + " " + kDayCycleForm);
    if (!json.contains("version") || !json["version"].is_number_integer() || json["version"].get<long long>() != 1)
        return cycle_error(source, "/version", "\"version\" must be 1",
                           std::string("Add \"version\": 1. ") + kDayCycleForm);

    auto doc = std::make_shared<DayCycleDoc>();
    if (json.contains("curves")) {
        const Json& curves = json["curves"];
        if (!curves.is_object())
            return cycle_error(source, "/curves", "\"curves\" must be an object of curve name to curve", kDayCycleForm);
        const auto& names = daycycle_curve_names();
        for (auto it = curves.begin(); it != curves.end(); ++it) {
            const std::string& name = it.key();
            const std::string ptr = "/curves/" + name;
            if (std::find(names.begin(), names.end(), name) == names.end())
                return cycle_error(source, ptr, std::format("'{}' is not a curve a day cycle has", name),
                                   did_you_mean(name, names) + " The curves are: " + join(names, ", ") + ".");
            const std::string what = std::format("{}: {}", source, ptr);
            const Json& value = it.value();
            auto scalar = [&](Curve& out) -> std::optional<Error> {
                auto c = Curve::parse(value, what);
                if (!c) return c.error();
                for (const CurveKey& k : c->keys)
                    if (k.t < 0.0f || k.t > 24.0f)
                        return cycle_error(source, ptr, std::format("a key is at hour {}, outside 0..24", k.t),
                                           "The x axis of a day cycle curve is the hour of the day, 0 to 24.");
                out = std::move(*c);
                return std::nullopt;
            };
            auto colour = [&](Gradient& out) -> std::optional<Error> {
                auto g = Gradient::parse(value, what);
                if (!g) return g.error();
                for (const GradientKey& k : g->keys)
                    if (k.t < 0.0f || k.t > 24.0f)
                        return cycle_error(source, ptr, std::format("a key is at hour {}, outside 0..24", k.t),
                                           "The x axis of a day cycle curve is the hour of the day, 0 to 24.");
                out = std::move(*g);
                return std::nullopt;
            };
            std::optional<Error> err;
            if (name == "sunIntensity")
                err = scalar(doc->sunIntensity);
            else if (name == "sunColor")
                err = colour(doc->sunColor);
            else if (name == "moonIntensity")
                err = scalar(doc->moonIntensity);
            else if (name == "moonColor")
                err = colour(doc->moonColor);
            else if (name == "ambientLight")
                err = colour(doc->ambientLight);
            else if (name == "fogColor")
                err = colour(doc->fogColor);
            else if (name == "tint2D")
                err = colour(doc->tint2D);
            else if (name == "fogDensity")
                err = scalar(doc->fogDensity);
            else if (name == "skyExposure")
                err = scalar(doc->skyExposure);
            else if (name == "cloudCoverage")
                err = scalar(doc->cloudCoverage);
            else
                err = scalar(doc->skyStars);
            if (err) return *err;
        }
    }
    if (json.contains("events")) {
        const Json& events = json["events"];
        if (!events.is_array())
            return cycle_error(source, "/events", "\"events\" must be an array of {\"hour\", \"name\"}", kDayCycleForm);
        if (int(events.size()) > kDayCycleMaxEvents)
            return cycle_error(source, "/events",
                               std::format("{} events, at most {} are allowed", events.size(), kDayCycleMaxEvents),
                               "Drop the events scripts do not listen to.");
        static const std::vector<std::string> evKeys = {"hour", "name"};
        for (std::size_t i = 0; i < events.size(); ++i) {
            const Json& e = events[i];
            const std::string ptr = "/events/" + std::to_string(i);
            if (!e.is_object())
                return cycle_error(source, ptr, "an event is an object {\"hour\": 6, \"name\": \"dawn\"}",
                                   kDayCycleForm);
            for (auto it = e.begin(); it != e.end(); ++it)
                if (std::find(evKeys.begin(), evKeys.end(), it.key()) == evKeys.end())
                    return cycle_error(source, ptr + "/" + it.key(),
                                       std::format("unknown key '{}' in an event", it.key()),
                                       did_you_mean(it.key(), evKeys) + " An event has \"hour\" and \"name\".");
            if (!e.contains("hour") || !e["hour"].is_number() || !std::isfinite(e["hour"].get<double>()) ||
                e["hour"].get<double>() < 0.0 || e["hour"].get<double>() >= 24.0)
                return cycle_error(source, ptr + "/hour", "\"hour\" must be a number from 0 up to (not including) 24",
                                   "Write the hour of the day, 18.5 is half past six in the evening.");
            if (!e.contains("name") || !e["name"].is_string() || e["name"].get<std::string>().empty())
                return cycle_error(source, ptr + "/name", "\"name\" must be a non-empty text",
                                   "The name is the game event scripts listen for: world.on(name, ...).");
            doc->events.push_back(DayCycleEvent{e["hour"].get<double>(), e["name"].get<std::string>()});
        }
        std::stable_sort(doc->events.begin(), doc->events.end(),
                         [](const DayCycleEvent& a, const DayCycleEvent& b) { return a.hour < b.hour; });
    }
    return std::shared_ptr<const DayCycleDoc>(std::move(doc));
}

namespace {
struct CacheEntry {
    std::int64_t mtime = 0;
    std::int64_t size = 0;
    std::uint64_t hash = 0;  // of the text: a save within the settle time keeps the file's time and, often, its size
    std::shared_ptr<const DayCycleDoc> doc;
};
std::uint64_t content_hash(std::string_view text) {
    std::uint64_t h = 1469598103934665603ULL;  // FNV-1a
    for (unsigned char c : text) h = (h ^ c) * 1099511628211ULL;
    return h;
}
std::mutex g_cacheMutex;
std::map<std::string, CacheEntry>& cache() {
    static auto* c = new std::map<std::string, CacheEntry>();  // leaked: a game may step while statics are destroyed
    return *c;
}
}  // namespace

Result<std::shared_ptr<const DayCycleDoc>> load_daycycle(std::string_view pathView) {
    const std::string path(pathView);
    const std::int64_t mtime = fs::modified_time(path);
    const std::int64_t size = fs::file_size(path);
    std::shared_ptr<const DayCycleDoc> cached;
    std::uint64_t cachedHash = 0;
    VfxCacheUse use = VfxCacheUse::Parse;
    {
        std::lock_guard lock(g_cacheMutex);
        auto it = cache().find(path);
        if (it != cache().end()) {
            // As the timeline and vfx loaders: a file saved in the last two seconds is also compared by content (a file's time
            // moves in steps, about 15 ms on Windows, and a second save of the same size can keep the same time).
            use = vfx_cache_use(mtime, size, fs::file_time_ns(std::filesystem::file_time_type::clock::now()), true,
                                it->second.mtime, it->second.size, false);
            if (use != VfxCacheUse::Parse) {
                cached = it->second.doc;
                cachedHash = it->second.hash;
            }
        }
    }
    if (use == VfxCacheUse::Trust) return cached;
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the day cycle: " + text.error().message,
                          text.error().hint.empty() ? "Day cycles are *.daycycle.json files; check the path."
                                                    : text.error().hint);
    const std::uint64_t hash = content_hash(*text);
    if (cached && hash == cachedHash) return cached;
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto parsed = parse_daycycle(*json, path);
    if (!parsed) return parsed.error();
    auto doc = std::make_shared<DayCycleDoc>(**parsed);
    doc->mtime = mtime;
    std::shared_ptr<const DayCycleDoc> shared = doc;
    std::lock_guard lock(g_cacheMutex);
    cache()[path] = CacheEntry{mtime, size, hash, shared};
    return shared;
}

void clear_daycycle_cache() {
    std::lock_guard lock(g_cacheMutex);
    cache().clear();
}

// --------------------------------------------------------------------------------------------------------- system --

namespace {

void warn_once_flag(bool& flag, const std::string& text) {
    if (flag) return;
    flag = true;
    FA_WARN("timeOfDay", "{}", text);
}

bool usable(const World& w, Entity e) { return !e.is_null() && w.alive(e) && !w.pending_destroy(e); }

// The values the system drives, by name. A field whose target is missing is not touched.
struct Targets {
    Light* sun = nullptr;
    Light* moon = nullptr;
    SceneSettings* ss = nullptr;
};
enum Field {
    SunColor,
    SunIntensity,
    MoonColor,
    MoonIntensity,
    Ambient,
    FogColor,
    FogDensity,
    SkyExposure,
    CloudCoverage,
    SkyStars,
    Tint2D,
    kFields
};
const char* const kFieldNames[kFields] = {"sunColor",      "sunIntensity", "moonColor",  "moonIntensity",
                                          "ambientLight",  "fogColor",     "fogDensity", "skyExposure",
                                          "cloudCoverage", "skyStars",     "tint2D"};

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
        case SunColor: return t.sun ? col(t.sun->color) : 0;
        case SunIntensity: return t.sun ? one(t.sun->intensity) : 0;
        case MoonColor: return t.moon ? col(t.moon->color) : 0;
        case MoonIntensity: return t.moon ? one(t.moon->intensity) : 0;
        case Ambient: return col(t.ss->ambientLight);
        case FogColor: return col(t.ss->fogColor);
        case FogDensity: return one(t.ss->fogDensity);
        case SkyExposure: return one(t.ss->skyExposure);
        case CloudCoverage: return one(t.ss->cloudCoverage);
        case SkyStars: return one(t.ss->skyStars);
        case Tint2D: return col(t.ss->tint2D);
        default: return 0;
    }
}
void write_field(Field f, Targets& t, const float v[4]) {
    auto col = [&](Color& c) { c = Color{v[0], v[1], v[2], v[3]}; };
    switch (f) {
        case SunColor: col(t.sun->color); break;
        case SunIntensity: t.sun->intensity = v[0]; break;
        case MoonColor: col(t.moon->color); break;
        case MoonIntensity: t.moon->intensity = v[0]; break;
        case Ambient: col(t.ss->ambientLight); break;
        case FogColor: col(t.ss->fogColor); break;
        case FogDensity: t.ss->fogDensity = v[0]; break;
        case SkyExposure: t.ss->skyExposure = v[0]; break;
        case CloudCoverage: t.ss->cloudCoverage = v[0]; break;
        case SkyStars: t.ss->skyStars = v[0]; break;
        case Tint2D: col(t.ss->tint2D); break;
        default: break;
    }
}

Light* directional_light(World& world, Entity e, bool& warned, const char* role) {
    if (!usable(world, e)) return nullptr;
    Light* l = world.get<Light>(e);
    if (!l || l->type != LightType::Directional) {
        warn_once_flag(
            warned,
            std::format("TimeOfDay.{} names an entity that has no directional Light, so it is not lit by the {}. "
                        "Hint: add a Light component of type Directional to that entity (a Transform is turned "
                        "to aim it).",
                        role, role));
        return nullptr;
    }
    return l;
}

// A TimeOfDay that stops driving (disabled, destroyed with its entity still alive is not seen): put the authored values back where
// nobody else changed them since.
void release(TimeOfDay& tod, Targets t) {
    for (int i = 0; i < kFields; ++i) {
        auto it = tod.rt.outdoor.slots.find(kFieldNames[i]);
        if (it == tod.rt.outdoor.slots.end() || !it->second.known) continue;
        float cur[4];
        const int n = read_field(Field(i), t, cur);
        if (n > 0 && std::memcmp(cur, it->second.written, sizeof(float) * std::size_t(n)) == 0)
            write_field(Field(i), t, it->second.base);
    }
    tod.rt.outdoor.clear();
}

// The base and the written value of every driven field as float bits, in TimeOfDay.outdoorBase (a saved game keeps them).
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

// A hash of what outdoor_to_json would write, with no allocation: a step that changed no slot does not rebuild the Json.
std::uint64_t outdoor_signature(const OutdoorState& st) {
    std::uint64_t h = 1469598103934665603ULL;  // FNV-1a
    auto mix = [&h](const void* data, std::size_t n) {
        const unsigned char* p = static_cast<const unsigned char*>(data);
        for (std::size_t i = 0; i < n; ++i) h = (h ^ p[i]) * 1099511628211ULL;
    };
    for (const auto& [name, slot] : st.slots) {
        if (!slot.known || !slot.driven) continue;
        mix(name.data(), name.size());
        mix(slot.base, sizeof slot.base);
        mix(slot.written, sizeof slot.written);
    }
    return h;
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
        OutdoorSlot& slot = st.slot(kFieldNames[f]);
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
        if (!ok) {
            st.slots.erase(kFieldNames[f]);
            continue;
        }
        slot.known = true;
        slot.driven = true;
    }
}

}  // namespace

void update_time_of_day(World& world, float dt) {
    const TypeInfo* type = &World::type_of<TimeOfDay>();
    // The weather wrote on top of last step's values: put them back first, so what this system reads is its own output (or an edit).
    weather_undo_frame(world);
    if (world.count(type) == 0) return;
    TimeOfDay* driver = nullptr;
    Entity driverEntity = kNullEntity;
    SceneSettings& ss = world.settings();
    for (Entity e : world.entities_with(type)) {
        if (!usable(world, e)) continue;
        TimeOfDay* tp = world.get<TimeOfDay>(e);
        if (!tp) continue;
        if (!world.active_in_hierarchy(e)) {
            if (!tp->rt.outdoor.empty()) {
                Targets t{usable(world, tp->sun) ? world.get<Light>(tp->sun) : nullptr,
                          usable(world, tp->moon) ? world.get<Light>(tp->moon) : nullptr, &ss};
                release(*tp, t);
                tp->outdoorBase = Json::object();
                tp->rt.outdoorSigSet = false;
            }
            continue;
        }
        if (driver) {
            warn_once_flag(tp->rt.warnedSecond,
                           "a second active TimeOfDay is ignored: a world has one sky, and the first one drives "
                           "it. Hint: delete the extra TimeOfDay component or switch it off.");
            continue;
        }
        driver = tp;
        driverEntity = e;
    }
    if (!driver) return;
    TimeOfDay& tod = *driver;
    TimeOfDayRuntime& rt = tod.rt;
    (void)driverEntity;

    // The clock. A time a script or the editor wrote is taken as it is (no event is sent for the jump).
    const bool first = !rt.seen;
    if (first)
        outdoor_from_json(tod.outdoorBase, rt.outdoor);  // a loaded game: the base the system kept before the save
    if (first || tod.time != rt.lastTime) rt.hour = double(tod.time);
    rt.seen = true;
    rt.hour = wrap24(rt.hour);
    int doy = std::clamp(int(tod.dayOfYear), 1, 365);
    const double dayLength = double(tod.dayLength);
    if (!first && dayLength > 0.0 && dt > 0.0f && std::isfinite(dayLength)) {
        const double from = rt.hour;
        const double to = from + double(dt) / dayLength * 24.0;
        auto events = time_of_day_events_between(from, to, double(doy), double(tod.latitude), rt.cycle.get());
        const long long days = (long long)std::floor(to / 24.0);
        rt.hour = wrap24(to);
        doy = int((((long long)doy - 1 + days) % 365 + 365) % 365) + 1;
        for (const TimeOfDayEvent& ev : events) {
            Json data = Json::object();
            data["hour"] = std::round(ev.hour * 1000.0) / 1000.0;
            const char* name = ev.kind == TimeOfDayEventKind::Hour      ? "timeOfDay.hour"
                               : ev.kind == TimeOfDayEventKind::Sunrise ? "timeOfDay.sunrise"
                               : ev.kind == TimeOfDayEventKind::Sunset  ? "timeOfDay.sunset"
                                                                        : nullptr;
            world.events().game.push_back(GameEvent{name ? std::string(name) : ev.name, std::move(data), driverEntity});
        }
    }
    tod.time = float(rt.hour);
    rt.lastTime = tod.time;
    tod.dayOfYear = doy;

    // The document: read again when the path changes, and every 60 steps in case the file changed on disk (a changed modification
    // time or size, or a save within the last two seconds that kept both). A file that fails is reported once per change; on a hot edit that breaks it the previous document is kept.
    if (rt.loadedCycle != tod.cycle || (!tod.cycle.empty() && ++rt.sinceCycleCheck >= 60)) {
        rt.sinceCycleCheck = 0;
        const bool pathChanged = rt.loadedCycle != tod.cycle;
        if (tod.cycle.empty()) {
            rt.cycle.reset();
            rt.cycleMtime = rt.cycleSize = -1;
            rt.cycleFailed = false;
        } else {
            const std::int64_t mtime = fs::modified_time(tod.cycle), size = fs::file_size(tod.cycle);
            // load_daycycle answers from its cache with no read while the file's time and size are the same and settled; within
            // two seconds of a save it compares the text, so a save that kept the time and the size is seen as well.
            const bool changed = pathChanged || mtime != rt.cycleMtime || size != rt.cycleSize;
            // A file that failed (broken, or gone: its time is -1) is not read again until its time or size changes.
            if (changed || (rt.cycle && !rt.cycleFailed)) {
                rt.cycleMtime = mtime;
                rt.cycleSize = size;
                ++rt.cycleLoads;
                auto loaded = load_daycycle(tod.cycle);
                rt.cycleFailed = !loaded;
                if (loaded) {
                    rt.cycle = *loaded;
                } else if (changed) {
                    if (pathChanged) rt.cycle.reset();
                    FA_WARN("timeOfDay", "TimeOfDay.cycle: {} Hint: {} {}", loaded.error().message, loaded.error().hint,
                            rt.cycle ? "The previous document is kept until the file is fixed."
                                     : "The built-in day is used.");
                }
            }
        }
        rt.loadedCycle = tod.cycle;
    }

    Targets t{directional_light(world, tod.sun, rt.warnedSun, "sun"),
              directional_light(world, tod.moon, rt.warnedMoon, "moon"), &ss};
    OutdoorBase base;
    float cur[4];
    float baseVal[kFields][4] = {};
    for (int i = 0; i < kFields; ++i) {
        const int n = read_field(Field(i), t, cur);
        if (n == 0) continue;
        OutdoorSlot& slot = rt.outdoor.slot(kFieldNames[i]);
        if (first && slot.driven) {
            // A loaded game: a colour went through a file that keeps 8 bits per channel, so what the world holds is the value the
            // system wrote, rounded. Within that rounding it is still the system's own value, not an edit.
            bool close = true;
            for (int k = 0; k < n; ++k) close = close && std::abs(cur[k] - slot.written[k]) <= 0.01f;
            if (close) std::memcpy(slot.written, cur, sizeof(float) * std::size_t(n));
        }
        const float* b = slot.adopt(cur, n);
        std::memcpy(baseVal[i], b, sizeof(float) * std::size_t(n));
    }
    if (t.sun) {
        base.sunColor = Color{baseVal[SunColor][0], baseVal[SunColor][1], baseVal[SunColor][2], baseVal[SunColor][3]};
        base.sunIntensity = baseVal[SunIntensity][0];
    }
    if (t.moon) {
        base.moonColor =
            Color{baseVal[MoonColor][0], baseVal[MoonColor][1], baseVal[MoonColor][2], baseVal[MoonColor][3]};
        base.moonIntensity = baseVal[MoonIntensity][0];
    }
    base.ambientLight = Color{baseVal[Ambient][0], baseVal[Ambient][1], baseVal[Ambient][2], baseVal[Ambient][3]};
    base.fogColor = Color{baseVal[FogColor][0], baseVal[FogColor][1], baseVal[FogColor][2], baseVal[FogColor][3]};
    base.tint2D = Color{baseVal[Tint2D][0], baseVal[Tint2D][1], baseVal[Tint2D][2], baseVal[Tint2D][3]};

    SkyInput in;
    in.hour = rt.hour;
    in.latitude = double(tod.latitude);
    in.dayOfYear = double(doy);
    in.northDeg = double(tod.north);
    const bool tints = ss.skyModel == SkyModel::Physical && ss.skyTintsSun && ss.skyMaterial.empty();
    const TimeOfDayValues v = evaluate_time_of_day(in, rt.cycle.get(), base, tints);

    auto put = [&](Field f, const float* val, int n) {
        float full[4] = {val[0], n > 1 ? val[1] : 0, n > 2 ? val[2] : 0, n > 3 ? val[3] : 0};
        write_field(f, t, full);
        rt.outdoor.slot(kFieldNames[f]).wrote(full, n);
    };
    auto put_colour = [&](Field f, Color c) {
        const float a[4] = {c.r, c.g, c.b, baseVal[f][3]};  // alpha stays the authored one
        put(f, a, 4);
    };
    auto put_scalar = [&](Field f, float s) { put(f, &s, 1); };
    if (t.sun) {
        put_colour(SunColor, v.sunColor);
        put_scalar(SunIntensity, v.sunIntensity);
        if (Transform* tr = world.get<Transform>(tod.sun)) tr->rotation = light_rotation_toward(v.sky.sunDir);
    }
    if (t.moon) {
        put_colour(MoonColor, v.moonColor);
        put_scalar(MoonIntensity, v.moonIntensity);
        if (Transform* tr = world.get<Transform>(tod.moon)) tr->rotation = light_rotation_toward(v.sky.moonDir);
    }
    put_colour(Ambient, v.ambientLight);
    put_colour(FogColor, v.fogColor);
    put_scalar(SkyStars, v.skyStars);
    if (tod.tint2D) put_colour(Tint2D, v.tint2D);
    if (v.fogDensity) put_scalar(FogDensity, *v.fogDensity);
    if (v.skyExposure) put_scalar(SkyExposure, *v.skyExposure);
    if (v.cloudCoverage) put_scalar(CloudCoverage, *v.cloudCoverage);
    // A field a cycle stopped driving (its curve was removed by a hot edit): back to its base, and the slot is free.
    const bool drives[kFields] = {true,
                                  true,
                                  true,
                                  true,
                                  true,
                                  true,
                                  v.fogDensity.has_value(),
                                  v.skyExposure.has_value(),
                                  v.cloudCoverage.has_value(),
                                  true,
                                  tod.tint2D};
    for (int i = FogDensity; i < kFields; ++i) {
        auto it = rt.outdoor.slots.find(kFieldNames[i]);
        if (drives[i] || it == rt.outdoor.slots.end() || !it->second.driven) continue;
        float now[4];
        const int n = read_field(Field(i), t, now);
        if (n > 0 && std::memcmp(now, it->second.written, sizeof(float) * std::size_t(n)) == 0)
            write_field(Field(i), t, it->second.base);
        rt.outdoor.slots.erase(it);
    }
    // Written only when a slot changed: a steady day (no time passing, nothing edited) leaves the component alone.
    const std::uint64_t sig = outdoor_signature(rt.outdoor);
    if (!rt.outdoorSigSet || sig != rt.outdoorSig) {
        tod.outdoorBase = outdoor_to_json(rt.outdoor);
        rt.outdoorSig = sig;
        rt.outdoorSigSet = true;
    }
    ss.skyMoonDirection = v.sky.moonDir;
    ss.skyMoonPhase = v.sky.moonPhase;
}

namespace {

// The TimeOfDay that drives the world: the first one that is on.
const TimeOfDay* active_time_of_day(World& world) {
    const TypeInfo* type = &World::type_of<TimeOfDay>();
    if (world.count(type) == 0) return nullptr;
    for (Entity e : world.entities_with(type)) {
        if (!usable(world, e) || !world.active_in_hierarchy(e)) continue;
        if (const TimeOfDay* tod = world.get<TimeOfDay>(e)) return tod;
    }
    return nullptr;
}

}  // namespace

std::optional<float> present_time_of_day(World& world) {
    const TimeOfDay* tod = active_time_of_day(world);
    return tod ? std::optional<float>(tod->time) : std::nullopt;
}

std::optional<TimeOfDayPreview> preview_time_of_day(World& world, double hour) {
    const TimeOfDay* tod = active_time_of_day(world);
    if (!tod) return std::nullopt;

    // The authored base, as update_time_of_day() finds it, on a copy: nothing of the world changes.
    OutdoorState state = tod->rt.outdoor;
    if (!tod->rt.seen) outdoor_from_json(tod->outdoorBase, state);
    Light* sunLight = usable(world, tod->sun) ? world.get<Light>(tod->sun) : nullptr;
    Light* moonLight = usable(world, tod->moon) ? world.get<Light>(tod->moon) : nullptr;
    if (sunLight && sunLight->type != LightType::Directional) sunLight = nullptr;
    if (moonLight && moonLight->type != LightType::Directional) moonLight = nullptr;
    SceneSettings& ss = world.settings();
    const Targets t{sunLight, moonLight, &ss};
    float cur[4];
    float baseVal[kFields][4] = {};
    for (int i = 0; i < kFields; ++i) {
        const int n = read_field(Field(i), t, cur);
        if (n == 0) continue;
        const float* b = state.slot(kFieldNames[i]).adopt(cur, n);
        std::memcpy(baseVal[i], b, sizeof(float) * std::size_t(n));
    }
    auto colour = [&](Field f) { return Color{baseVal[f][0], baseVal[f][1], baseVal[f][2], baseVal[f][3]}; };
    OutdoorBase base;
    if (sunLight) {
        base.sunColor = colour(SunColor);
        base.sunIntensity = baseVal[SunIntensity][0];
    }
    if (moonLight) {
        base.moonColor = colour(MoonColor);
        base.moonIntensity = baseVal[MoonIntensity][0];
    }
    base.ambientLight = colour(Ambient);
    base.fogColor = colour(FogColor);
    base.tint2D = colour(Tint2D);

    std::shared_ptr<const DayCycleDoc> cycle = tod->rt.cycle;
    if (!cycle && !tod->cycle.empty())
        if (auto loaded = load_daycycle(tod->cycle)) cycle = *loaded;
    SkyInput in;
    in.hour = wrap24(hour);
    in.latitude = double(tod->latitude);
    in.dayOfYear = double(std::clamp(int(tod->dayOfYear), 1, 365));
    in.northDeg = double(tod->north);
    const bool tints = ss.skyModel == SkyModel::Physical && ss.skyTintsSun && ss.skyMaterial.empty();

    TimeOfDayPreview out;
    out.values = evaluate_time_of_day(in, cycle.get(), base, tints);
    out.sun = sunLight ? tod->sun : kNullEntity;
    out.moon = moonLight ? tod->moon : kNullEntity;
    auto travel = [&](Entity e, Vec3 towardBody) {
        Vec3 d = towardBody * -1.0f;
        if (!e.is_null())
            if (const Entity parent = world.parent(e); !parent.is_null())
                d = world.world_matrix(parent).transform_dir(d);
        return length_sq(d) > 1e-12f ? normalize(d) : Vec3{0, -1, 0};
    };
    out.sunTravel = travel(out.sun, out.values.sky.sunDir);
    out.moonTravel = travel(out.moon, out.values.sky.moonDir);
    return out;
}

}  // namespace fa
