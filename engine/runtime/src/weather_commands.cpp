// weather.covered (docs/outdoors/OUTDOORS_WEATHER.md, "Precipitation"): whether a point is under a roof, from the cover map of the
// weather.
#include <cmath>
#include <algorithm>
#include <format>

#include "engine_impl.h"
#include "fa/scene/footprints.h"
#include "fa/scene/weather.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double number_arg(const Json& a, const char* key) {
    const auto it = a.find(key);
    if (it == a.end() || !it->is_number())
        throw CommandError("invalid_argument", std::format("weather.covered: `{}` must be a number.", key),
                           "Example: weather.covered {\"x\": 4, \"y\": 1.5, \"z\": -2}.");
    const double v = it->get<double>();
    if (!std::isfinite(v))
        throw CommandError("invalid_argument", std::format("weather.covered: `{}` must be a finite number.", key),
                           "Give the world position of the point in metres.");
    return v;
}

}  // namespace

void register_weather_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"weather.covered", "Is a world point under a roof? Read from the cover map of the weather's precipitation.",
         "Asks the cover map (docs/outdoors/OUTDOORS_WEATHER.md, \"Precipitation\") about the world point (x, y, z) in "
         "metres. The map "
         "is a "
         "32 x 32 grid of 1 m cells around the active perspective camera, rebuilt a few cells a step with rays cast "
         "straight up from "
         "the camera's height (12 m long, static colliders only). Result: {covered, known, roofY}. `known` is false "
         "when the map "
         "cannot say: no Weather drives the world, `precipitationParticles` is off, nothing is falling or wet yet, the "
         "camera is "
         "orthographic (the map is 3D only), the point is more than 16 m from the camera or its cell has not been "
         "measured yet; "
         "`covered` is then false. `covered` is true when the cell has a roof above the camera's height and the point "
         "is below it; "
         "`roofY` is the height of that roof (null when there is none). A roof lower than the camera does not count. "
         "Example: weather.covered {\"x\": 4, \"y\": 1.5, \"z\": -2}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["x","y","z"],"properties":{
               "x":{"type":"number","description":"World x in metres."},
               "y":{"type":"number","description":"World y (up) in metres."},
               "z":{"type":"number","description":"World z in metres."}}})"),
         true, "scene"},
        [&I](const Json& a) {
            const Vec3 p{float(number_arg(a, "x")), float(number_arg(a, "y")), float(number_arg(a, "z"))};
            const PrecipitationCover& cover = weather_store(std::as_const(I.world)).precip.cover;
            float roof = 0.0f;
            const CoverState s = cover.state_at(p, &roof);
            Json out = Json::object(
                {{"covered", s == CoverState::Covered && p.y < roof}, {"known", s != CoverState::Unknown}});
            out["roofY"] = s == CoverState::Covered ? Json(std::round(double(roof) * 1000.0) / 1000.0) : Json(nullptr);
            return out;
        });
    declare_command_capabilities(I.commands, {{"weather.covered", capability_sets::reads()}});

    I.commands.add(
        {"footprints.list",
         "The prints the Footprints components of the scene have made: the live marks of each, and why a mark would "
         "not appear now.",
         "Lists, for every entity with Footprints (or only `entity`), the live marks that the engine made for it "
         "(docs/outdoors/OUTDOORS_WEATHER.md, "
         "\"Footprints\"): position in world units, whether it is a snow or a mud print, its age in seconds and its "
         "opacity now. "
         "Result: {weather, ground, count, total, entities:[{entity, ground, reason, count, marks:[{x, y, z, kind, "
         "age, "
         "opacity}]}]}. Every entity with Footprints is listed, with count 0 when it has no marks. `weather` is "
         "false when no Weather drives the world (then there are no marks); `ground` is \"snow\", \"mud\" or \"dry\": "
         "what the ground is now for the Weather's snowCover and wetness against the thresholds (minSnow, "
         "minWetness) of that entity (the top-level one is the first entity listed). `reason` says why the entity "
         "leaves nothing now: \"no Weather\", \"disabled\", \"no step has run yet\", \"dry ground\" or \"no ground\" "
         "(the last ray found none); null when nothing stops it. "
         "`total` counts every mark of the world (cap 256). Read-only. Example: footprints.list {\"entity\": \"hero\"}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string",
               "description":"Entity id or name; only its marks. Default: every entity with Footprints."}}})"),
         true, "scene"},
        [&I](const Json& a) {
            const World& w = I.world;
            const WeatherOutput& o = weather_output(w);
            Entity only = kNullEntity;
            if (const auto it = a.find("entity"); it != a.end()) {
                if (!it->is_string())
                    throw CommandError("invalid_argument", "footprints.list: `entity` must be a string.",
                                       "Example: footprints.list {\"entity\": \"hero\"}.");
                only = w.find(it->get<std::string>());
                if (only.is_null())
                    throw CommandError("not_found",
                                       std::format("footprints.list: no entity '{}'.", it->get<std::string>()),
                                       "Give the id or the name of an entity with a Footprints component.");
            }
            Json list = Json::array();
            int count = 0;
            std::string firstGround = "dry";
            bool first = true;
            for (const Entity owner : w.entities_with<Footprints>()) {
                if (!only.is_null() && owner != only) continue;
                const Footprints* fp = w.get<Footprints>(owner);
                if (!fp) continue;
                const FootprintCache::State* st = I.footprints.find(owner);
                const char* ground = o.snowCover >= fp->minSnow && o.snowCover > 0.0f  ? "snow"
                                     : o.wetness >= fp->minWetness && o.wetness > 0.0f ? "mud"
                                                                                       : "dry";
                if (first) {
                    first = false;
                    firstGround = ground;
                }
                // Why this entity leaves nothing now (null when it does or has, and nothing stops it).
                const char* reason = !o.active                      ? "no Weather"
                                     : !fp->enabled                 ? "disabled"
                                     : !st                          ? "no step has run yet"
                                     : std::string(ground) == "dry" ? "dry ground"
                                     : st->skip                     ? st->skip
                                                                    : nullptr;
                Json marks = Json::array();
                if (st)
                    for (const FootprintCache::Mark& m : st->marks) {
                        if (!w.alive(m.entity)) continue;
                        const Vec3 p = w.world_matrix(m.entity).translation();
                        const auto r3 = [](double v) { return std::round(v * 1000.0) / 1000.0; };
                        const float fade = fp->lifetime > 0.0f ? m.age / fp->lifetime : 0.0f;
                        marks.push_back(Json::object(
                            {{"x", r3(p.x)},
                             {"y", r3(p.y)},
                             {"z", r3(p.z)},
                             {"kind", m.snow ? "snow" : "mud"},
                             {"age", r3(m.age)},
                             {"opacity",
                              r3(m.opacity *
                                 std::clamp(std::min(1.0f, 2.0f * (1.0f - std::max(fade, m.buried))), 0.0f, 1.0f))}}));
                    }
                count += int(marks.size());
                list.push_back(Json::object({{"entity", w.id_of(owner)},
                                             {"ground", ground},
                                             {"reason", reason ? Json(reason) : Json(nullptr)},
                                             {"count", int(marks.size())},
                                             {"marks", std::move(marks)}}));
            }
            return Json::object({{"weather", o.active},
                                 {"ground", firstGround},
                                 {"count", count},
                                 {"total", I.footprints.total_marks()},
                                 {"entities", std::move(list)}});
        });
    declare_command_capabilities(I.commands, {{"footprints.list", capability_sets::reads()}});
}

}  // namespace fa
