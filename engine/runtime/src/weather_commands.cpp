// weather.covered (docs/OUTDOORS.md, "Precipitation"): whether a point is under a roof, from the cover map of the weather.
#include <cmath>
#include <format>

#include "engine_impl.h"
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
         "Asks the cover map (docs/OUTDOORS.md, \"Precipitation\") about the world point (x, y, z) in metres. The map is a "
         "32 x 32 grid of 1 m cells around the active perspective camera, rebuilt a few cells a step with rays cast straight up from "
         "the camera's height (12 m long, static colliders only). Result: {covered, known, roofY}. `known` is false when the map "
         "cannot say: no Weather drives the world, `precipitationParticles` is off, nothing is falling or wet yet, the camera is "
         "orthographic (the map is 3D only), the point is more than 16 m from the camera or its cell has not been measured yet; "
         "`covered` is then false. `covered` is true when the cell has a roof above the camera's height and the point is below it; "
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
            Json out = Json::object({{"covered", s == CoverState::Covered && p.y < roof}, {"known", s != CoverState::Unknown}});
            out["roofY"] = s == CoverState::Covered ? Json(std::round(double(roof) * 1000.0) / 1000.0) : Json(nullptr);
            return out;
        });
    declare_command_capabilities(I.commands, {{"weather.covered", capability_sets::reads()}});
}

}  // namespace fa
