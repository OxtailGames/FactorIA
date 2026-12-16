// timeofday.evaluate (docs/outdoors/OUTDOORS_WEATHER.md, "Weather schema, checks and commands"): what the world's TimeOfDay gives at an hour, without running the game.
// It calls evaluate_time_of_day (fa/scene/time_of_day.h), the function the system uses every step, with the same cycle document,
// latitude, day of the year and authored base, and changes nothing in the world.
#include <algorithm>
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/time_of_day.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

Json vec_json(Vec3 v) { return Json::array({round3(v.x), round3(v.y), round3(v.z)}); }

Json colour_json(Color c) { return Json::array({round3(c.r), round3(c.g), round3(c.b)}); }

// The game drives only a directional Light; any other entity named as sun or moon is ignored.
const Light* directional(const World& w, Entity e) {
    if (!w.alive(e)) return nullptr;
    const Light* l = w.get<Light>(e);
    return l && l->type == LightType::Directional ? l : nullptr;
}

// The authored base of one driven field: what the system kept when it drives, else what the world holds now.
const float* kept_base(const TimeOfDay& tod, const char* name) {
    auto it = tod.rt.outdoor.slots.find(name);
    return it != tod.rt.outdoor.slots.end() && it->second.known ? it->second.base : nullptr;
}

}  // namespace

void register_timeofday_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"timeofday.evaluate", "What the TimeOfDay gives at an hour: sun and moon, light colours, ambient, fog, stars.",
         "Evaluates the sky of the scene's TimeOfDay (or of `entity`) at `time` (hour 0..24; default the component's "
         "current time) with its latitude, dayOfYear, north and `cycle` document, the same function the game uses "
         "every "
         "step, and changes nothing. Result: {entity, time, dayOfYear, cycle, sunDirection, sunElevation, "
         "moonDirection, "
         "moonElevation, moonPhase (0 new .. 1 full), moonAge, stars (0..1), sunColor, sunIntensity, moonColor, "
         "moonIntensity, ambientLight, fogColor, and fogDensity, skyExposure, cloudCoverage when the cycle draws "
         "them}. "
         "Directions are unit vectors from the ground towards the body; colours are [r,g,b]. The sun and moon "
         "intensities start from the directional Light of the `sun` and `moon` entities (their value at full day / "
         "full moon); an entity without a directional Light is ignored, as in the game. Use it "
         "to check a *.daycycle.json: call it at 0, 6, 12, 18 and 21. A cycle file that does not load is an error with "
         "the JSON pointer. Example: timeofday.evaluate {\"time\": 18.5}",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "entity":{"type":"string","description":"The entity (id or name) with the TimeOfDay component. Without it: the first one of the scene."},
               "time":{"type":"number","minimum":0,"maximum":24,"description":"Hour of the day, 0 to 24 (6.5 is half past six). Default: the component's current time."}}})"),
         true, "scene"},
        [&I](const Json& a) {
            World& w = I.world;
            const TypeInfo* type = &World::type_of<TimeOfDay>();
            Entity e;
            if (a.contains("entity") && !a["entity"].is_null()) {
                e = need_entity(w, a, "entity");
                if (!w.get<TimeOfDay>(e))
                    throw CommandError("invalid_argument",
                                       std::format("timeofday.evaluate: '{}' has no TimeOfDay component.", w.id_of(e)),
                                       "Add one: scene.add_component {\"id\": \"" + w.id_of(e) +
                                           "\", \"component\": \"TimeOfDay\"}.");
            } else {
                for (Entity c : w.entities_with(type))
                    if (w.alive(c) && w.get<TimeOfDay>(c)) {
                        e = c;
                        break;
                    }
                if (e.is_null())
                    throw CommandError("not_found", "timeofday.evaluate: the scene has no TimeOfDay.",
                                       "Add the component to an entity: scene.add_component {\"id\": \"sky\", "
                                       "\"component\": \"TimeOfDay\"} (docs/OUTDOORS.md).");
            }
            const TimeOfDay& tod = *w.get<TimeOfDay>(e);
            double hour = double(tod.time);
            if (a.contains("time") && !a["time"].is_null()) {
                const double t = a["time"].is_number() ? a["time"].get<double>() : std::nan("");
                if (!std::isfinite(t) || t < 0.0 || t > 24.0)
                    throw CommandError("invalid_argument",
                                       std::format("timeofday.evaluate: `time` must be an hour from 0 to 24, got {}.",
                                                   describe_json_value(a["time"])),
                                       "Example: \"time\": 18.5 (half past six in the evening).");
                hour = t;
            }
            std::shared_ptr<const DayCycleDoc> cycle;
            if (!tod.cycle.empty()) {
                auto loaded = load_daycycle(tod.cycle);
                if (!loaded.ok())
                    throw CommandError("invalid_argument", "timeofday.evaluate: " + loaded.error().message,
                                       loaded.error().hint);
                cycle = *loaded;
            }

            // The authored base, as the system reads it each step.
            const Light* sun = directional(w, tod.sun);
            const Light* moon = directional(w, tod.moon);
            const SceneSettings& ss = w.settings();
            OutdoorBase base;
            auto colour = [](const float* f) { return Color{f[0], f[1], f[2], f[3]}; };
            if (sun) {
                base.sunColor = sun->color;
                base.sunIntensity = sun->intensity;
                if (const float* b = kept_base(tod, "sunColor")) base.sunColor = colour(b);
                if (const float* b = kept_base(tod, "sunIntensity")) base.sunIntensity = b[0];
            }
            if (moon) {
                base.moonColor = moon->color;
                base.moonIntensity = moon->intensity;
                if (const float* b = kept_base(tod, "moonColor")) base.moonColor = colour(b);
                if (const float* b = kept_base(tod, "moonIntensity")) base.moonIntensity = b[0];
            }
            base.ambientLight = ss.ambientLight;
            base.fogColor = ss.fogColor;
            if (const float* b = kept_base(tod, "ambientLight")) base.ambientLight = colour(b);
            if (const float* b = kept_base(tod, "fogColor")) base.fogColor = colour(b);

            SkyInput in;
            in.hour = hour;
            in.latitude = double(tod.latitude);
            in.dayOfYear = double(std::clamp(int(tod.dayOfYear), 1, 365));
            in.northDeg = double(tod.north);
            const bool tints = ss.skyModel == SkyModel::Physical && ss.skyTintsSun && ss.skyMaterial.empty();
            const TimeOfDayValues v = evaluate_time_of_day(in, cycle.get(), base, tints);

            Json out = Json::object({{"entity", w.id_of(e)},
                                     {"time", round3(hour)},
                                     {"dayOfYear", int(in.dayOfYear)},
                                     {"cycle", tod.cycle},
                                     {"sunDirection", vec_json(v.sky.sunDir)},
                                     {"sunElevation", round3(double(v.sky.sunElevation))},
                                     {"moonDirection", vec_json(v.sky.moonDir)},
                                     {"moonElevation", round3(double(v.sky.moonElevation))},
                                     {"moonPhase", round3(double(v.sky.moonPhase))},
                                     {"moonAge", round3(double(v.sky.moonAge))},
                                     {"stars", round3(double(v.skyStars))},
                                     {"sunColor", colour_json(v.sunColor)},
                                     {"sunIntensity", round3(double(v.sunIntensity))},
                                     {"moonColor", colour_json(v.moonColor)},
                                     {"moonIntensity", round3(double(v.moonIntensity))},
                                     {"ambientLight", colour_json(v.ambientLight)},
                                     {"fogColor", colour_json(v.fogColor)}});
            if (v.fogDensity) out["fogDensity"] = round3(double(*v.fogDensity));
            if (v.skyExposure) out["skyExposure"] = round3(double(*v.skyExposure));
            if (v.cloudCoverage) out["cloudCoverage"] = round3(double(*v.cloudCoverage));
            return out;
        });
    declare_command_capabilities(I.commands, {{"timeofday.evaluate", capability_sets::reads()}});
}

}  // namespace fa
