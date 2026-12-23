#include "fa/scene/surface.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>
#include <utility>

#include "fa/core/json.h"
#include "fa/core/strings.h"

namespace fa {
namespace {

struct Builtin {
    const char* name;
    float grip, rolling, loose, dust;
    Color dustColor, markColor;
    const char* sound;
    const char* wet;
};

// The first one is the default surface.
const Builtin kBuiltins[] = {
    {"asphalt",
     1.0f,
     0.012f,
     0.0f,
     0.02f,
     {0.55f, 0.55f, 0.55f, 1},
     {0.04f, 0.04f, 0.04f, 0.85f},
     "tarmac",
     "wetAsphalt"},
    {"wetAsphalt", 0.7f, 0.013f, 0.0f, 0.25f, {0.75f, 0.78f, 0.82f, 1}, {0.05f, 0.05f, 0.06f, 0.35f}, "tarmac", ""},
    {"dirt", 0.7f, 0.030f, 0.7f, 0.7f, {0.55f, 0.42f, 0.28f, 1}, {0.22f, 0.15f, 0.09f, 0.8f}, "gravel", "wetDirt"},
    {"wetDirt", 0.5f, 0.060f, 0.8f, 0.2f, {0.33f, 0.24f, 0.15f, 1}, {0.16f, 0.10f, 0.06f, 0.9f}, "mud", ""},
    {"grass", 0.6f, 0.050f, 0.6f, 0.15f, {0.36f, 0.40f, 0.20f, 1}, {0.20f, 0.17f, 0.08f, 0.6f}, "grass", "wetGrass"},
    {"wetGrass", 0.4f, 0.070f, 0.7f, 0.1f, {0.30f, 0.34f, 0.18f, 1}, {0.17f, 0.13f, 0.06f, 0.75f}, "grass", ""},
    {"sand", 0.55f, 0.150f, 1.0f, 0.9f, {0.80f, 0.68f, 0.45f, 1}, {0.55f, 0.44f, 0.28f, 0.8f}, "sand", "wetSand"},
    {"wetSand", 0.6f, 0.120f, 0.8f, 0.2f, {0.60f, 0.49f, 0.32f, 1}, {0.40f, 0.31f, 0.20f, 0.85f}, "sand", ""},
    {"gravel", 0.65f, 0.040f, 0.9f, 0.6f, {0.60f, 0.56f, 0.50f, 1}, {0.30f, 0.27f, 0.23f, 0.7f}, "gravel", "wetGravel"},
    {"wetGravel", 0.55f, 0.045f, 0.9f, 0.15f, {0.45f, 0.42f, 0.38f, 1}, {0.22f, 0.20f, 0.17f, 0.7f}, "gravel", ""},
    {"snow", 0.35f, 0.040f, 0.8f, 0.8f, {0.92f, 0.94f, 0.98f, 1}, {0.62f, 0.66f, 0.74f, 0.75f}, "snow", "wetSnow"},
    {"wetSnow", 0.25f, 0.060f, 0.8f, 0.3f, {0.82f, 0.85f, 0.90f, 1}, {0.45f, 0.48f, 0.55f, 0.8f}, "snow", ""},
    {"ice", 0.12f, 0.010f, 0.0f, 0.05f, {0.85f, 0.90f, 0.95f, 1}, {0.75f, 0.82f, 0.90f, 0.3f}, "ice", "wetIce"},
    {"wetIce", 0.06f, 0.010f, 0.0f, 0.1f, {0.80f, 0.86f, 0.95f, 1}, {0.70f, 0.78f, 0.90f, 0.2f}, "ice", ""},
};

Surface from_builtin(const Builtin& b) {
    Surface s;
    s.name = b.name;
    s.grip = b.grip;
    s.rollingResistance = b.rolling;
    s.loose = b.loose;
    s.dust = b.dust;
    s.dustColor = b.dustColor;
    s.markColor = b.markColor;
    s.sound = b.sound;
    s.wet = b.wet;
    return s;
}

struct NumberKey {
    const char* key;
    float Surface::* field;
    float lo, hi;
};
const NumberKey kNumberKeys[] = {
    {"grip", &Surface::grip, 0.0f, 3.0f},
    {"rollingResistance", &Surface::rollingResistance, 0.0f, 1.0f},
    {"loose", &Surface::loose, 0.0f, 1.0f},
    {"dust", &Surface::dust, 0.0f, 1.0f},
};

const std::vector<std::string>& entry_keys() {
    static const std::vector<std::string> keys = {
        "base", "grip", "rollingResistance", "loose", "dust", "dustColor", "markColor", "sound", "wet"};
    return keys;
}

std::vector<std::string> builtin_names() {
    std::vector<std::string> names;
    names.reserve(std::size(kBuiltins));
    for (const Builtin& b : kBuiltins) names.emplace_back(b.name);
    return names;
}

// The built-ins with `surfaces` on top; what is wrong goes to `problems` (when there is one).
SurfaceTable build(const Json& surfaces, const std::string& pointer, std::vector<WorldProblem>* problems) {
    SurfaceTable table;
    const auto report = [&](bool error, std::string at, std::string message, std::string hint) {
        if (problems) problems->push_back({error, std::move(at), std::move(message), std::move(hint)});
    };
    if (surfaces.is_null()) return table;
    if (!surfaces.is_object()) {
        report(true, pointer,
               "\"surfaces\" must be an object of name -> settings, got " + describe_json_value(surfaces),
               "For example {\"tarmacRace\": {\"base\": \"asphalt\", \"grip\": 1.1}}.");
        return table;
    }
    if (surfaces.size() > static_cast<std::size_t>(kMaxSurfaces)) {
        report(true, pointer,
               "\"surfaces\" has " + std::to_string(surfaces.size()) + " entries, more than " +
                   std::to_string(kMaxSurfaces),
               "Remove the ones the game does not use.");
        return table;
    }
    const SurfaceTable builtins;
    for (auto it = surfaces.begin(); it != surfaces.end(); ++it) {
        const std::string& name = it.key();
        const std::string at = pointer + "/" + name;
        const Json& entry = it.value();
        if (name.empty()) {
            report(true, at, "a surface has an empty name", "Name it, for example \"tarmacRace\".");
            continue;
        }
        if (!entry.is_object()) {
            report(true, at, "surface \"" + name + "\" must be an object, got " + describe_json_value(entry),
                   "For example {\"base\": \"asphalt\", \"grip\": 1.1}.");
            continue;
        }
        const Surface* own = builtins.find(name);
        Surface s = own ? *own : builtins.get(kDefaultSurface);
        if (const auto base = entry.find("base"); base != entry.end()) {
            const Surface* found = base->is_string() ? builtins.find(base->get<std::string>()) : nullptr;
            if (found)
                s = *found;
            else
                report(true, at + "/base", "\"base\" must name a built-in surface, got " + describe_json_value(*base),
                       base->is_string() ? did_you_mean(base->get<std::string>(), builtin_names())
                                         : "Use one of asphalt, dirt, grass, sand, gravel, snow, ice or a wet one.");
        }
        s.name = name;
        for (auto e = entry.begin(); e != entry.end(); ++e) {
            const std::vector<std::string>& keys = entry_keys();
            if (std::find(keys.begin(), keys.end(), e.key()) == keys.end())
                report(true, at + "/" + e.key(), "\"" + e.key() + "\" is not a setting of a surface",
                       did_you_mean(e.key(), keys));
        }
        for (const NumberKey& k : kNumberKeys) {
            const auto v = entry.find(k.key);
            if (v == entry.end()) continue;
            const double d = v->is_number() ? v->get<double>() : std::nan("");
            if (d >= double(k.lo) && d <= double(k.hi))
                s.*(k.field) = static_cast<float>(d);
            else
                report(true, at + "/" + k.key,
                       std::string("\"") + k.key + "\" must be a number from " + std::format("{:g}", k.lo) + " to " +
                           std::format("{:g}", k.hi) + ", got " + describe_json_value(*v),
                       std::string("The built-in asphalt has grip 1 and rollingResistance 0.012."));
        }
        for (const auto& [key, field] : {std::pair<const char*, Color Surface::*>{"dustColor", &Surface::dustColor},
                                         std::pair<const char*, Color Surface::*>{"markColor", &Surface::markColor}}) {
            const auto v = entry.find(key);
            if (v == entry.end()) continue;
            Color c;
            std::string err;
            if (json_to(*v, c, &err))
                s.*field = c;
            else
                report(true, at + "/" + key, std::string("\"") + key + "\": " + err,
                       "Write it as \"#rrggbb\" or [r, g, b, a] from 0 to 1.");
        }
        for (const auto& [key, field] : {std::pair<const char*, std::string Surface::*>{"sound", &Surface::sound},
                                         std::pair<const char*, std::string Surface::*>{"wet", &Surface::wet}}) {
            const auto v = entry.find(key);
            if (v == entry.end()) continue;
            if (v->is_string())
                s.*field = v->get<std::string>();
            else
                report(true, at + "/" + key,
                       std::string("\"") + key + "\" must be a string, got " + describe_json_value(*v),
                       std::string("For example \"") + (std::string_view(key) == "wet" ? "wetAsphalt" : "tarmac") +
                           "\".");
        }
        table.set(std::move(s));
    }
    // `wet` may name a surface written later, so it is checked once the table is whole.
    for (auto it = surfaces.begin(); it != surfaces.end(); ++it) {
        if (!it.value().is_object()) continue;
        const Surface* s = table.find(it.key());
        if (!s || s->wet.empty() || table.find(s->wet)) continue;
        report(true, pointer + "/" + it.key() + "/wet", "no surface is called \"" + s->wet + "\"",
               did_you_mean(s->wet, table.names()));
    }
    return table;
}

float share(float v) { return v > 0.0f ? std::min(v, 1.0f) : 0.0f; }  // 0..1, NaN gives 0

// Moves every number and colour of `s` towards `to`; the sound is the one that weighs more.
void blend(Surface& s, const Surface& to, float grip, float t) {
    s.grip = lerp(s.grip, grip, t);
    s.rollingResistance = lerp(s.rollingResistance, to.rollingResistance, t);
    s.loose = lerp(s.loose, to.loose, t);
    s.dust = lerp(s.dust, to.dust, t);
    s.dustColor = lerp(s.dustColor, to.dustColor, t);
    s.markColor = lerp(s.markColor, to.markColor, t);
    if (t >= 0.5f) s.sound = to.sound;
}

}  // namespace

SurfaceTable::SurfaceTable() {
    list_.reserve(std::size(kBuiltins));
    for (const Builtin& b : kBuiltins) list_.push_back(from_builtin(b));
}

const Surface* SurfaceTable::find(std::string_view name) const {
    for (const Surface& s : list_)
        if (s.name == name) return &s;
    return nullptr;
}

const Surface& SurfaceTable::get(std::string_view name) const {
    if (const Surface* s = find(name)) return *s;
    const Surface* fallback = find(kDefaultSurface);
    return fallback ? *fallback : list_.front();
}

std::vector<std::string> SurfaceTable::names() const {
    std::vector<std::string> out;
    out.reserve(list_.size());
    for (const Surface& s : list_) out.push_back(s.name);
    return out;
}

void SurfaceTable::set(Surface surface) {
    for (Surface& s : list_)
        if (s.name == surface.name) {
            s = std::move(surface);
            return;
        }
    list_.push_back(std::move(surface));
}

std::vector<WorldProblem> surface_table_problems(const Json& surfaces, const std::string& pointer) {
    std::vector<WorldProblem> problems;
    build(surfaces, pointer, &problems);
    return problems;
}

SurfaceTable surface_table(const Json& surfaces) { return build(surfaces, "/surfaces", nullptr); }

Surface surface_under_weather(const SurfaceTable& table, std::string_view name, float wetness, float snowCover) {
    Surface out = table.get(name);
    const float wet = share(wetness);
    if (wet > 0.0f && !out.wet.empty())
        if (const Surface* w = table.find(out.wet)) {
            // Loose ground (sand) packs down when wet; a hard surface with less grip than its wet form keeps its own.
            const bool packs = out.loose >= 0.5f;
            blend(out, *w, packs ? w->grip : std::min(out.grip, w->grip), wet);
        }
    const float snow = share(snowCover);
    if (snow > 0.0f)
        if (const Surface* cover = table.find("snow")) blend(out, *cover, std::min(out.grip, cover->grip), snow);
    return out;
}

}  // namespace fa
