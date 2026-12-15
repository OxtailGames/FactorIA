// water.sample (docs/OUTDOORS.md, "Water"): where the surface of the Water components is at a world point, read from the same wave model
// (fa/scene/water.h) the water renderer and the buoyancy system use. It only reads the world.
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/scene/water.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

Vec3 read_position(const Json& a) {
    const auto it = a.find("position");
    const char* example = "Example: water.sample {\"position\": [4, 1.5, -2]}.";
    if (it == a.end() || !it->is_array() || it->size() != 3)
        throw CommandError("invalid_argument", "water.sample: `position` must be [x, y, z], the world point in metres.",
                           example);
    double v[3] = {0, 0, 0};
    for (std::size_t i = 0; i < 3; ++i) {
        const Json& n = (*it)[i];
        if (!n.is_number() || !std::isfinite(n.get<double>()) || std::fabs(n.get<double>()) > 1.0e7)
            throw CommandError(
                "invalid_argument",
                std::format("water.sample: position[{}] must be a finite number of at most 10000000.", i), example);
        v[i] = n.get<double>();
    }
    return {float(v[0]), float(v[1]), float(v[2])};
}

}  // namespace

void register_water_commands(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"water.sample",
         "Where is the water surface at a world point? Height, depth, normal and current of the Water components, "
         "waves included.",
         "Asks the Water components (docs/OUTDOORS.md, \"Water\") about the world point `position` [x, y, z] in "
         "metres, "
         "at the engine clock: the same deterministic waves the water renderer draws and a Buoyancy floats on. "
         "Result: {covered, height, depth, normal, flow, water}. `covered` is false when no active Water covers the "
         "point (then the other fields are null). `height` is the world y of the surface there, waves included; "
         "`depth` is height minus position y (positive = the point is under water); `normal` is the unit surface "
         "normal; `flow` is the current [x, z] in m/s; `water` is the id of the entity of the Water. When several "
         "Water cover the point, the lowest surface above it wins (the water it is in), else the highest below it. "
         "A river covers a strip as wide as its Spline, a plane its rectangle, an ocean everything. Example: "
         "water.sample {\"position\": [4, 1.5, -2]}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["position"],"properties":{
               "position":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,
                           "description":"World point [x, y, z] in metres."}}})"),
         true, "scene"},
        [&I](const Json& a) {
            const Vec3 p = read_position(a);
            const std::optional<WaterSample> s = water_sample_at(std::as_const(I.world), p, &I.buoyancy.cache(I.world));
            if (!s)
                return Json::object({{"covered", false},
                                     {"height", nullptr},
                                     {"depth", nullptr},
                                     {"normal", nullptr},
                                     {"flow", nullptr},
                                     {"water", nullptr}});
            return Json::object({{"covered", true},
                                 {"height", round3(double(s->height))},
                                 {"depth", round3(double(s->height) - double(p.y))},
                                 {"normal", Json::array({round3(double(s->normal.x)), round3(double(s->normal.y)),
                                                         round3(double(s->normal.z))})},
                                 {"flow", Json::array({round3(double(s->flow.x)), round3(double(s->flow.y))})},
                                 {"water", I.world.id_of(s->water)}});
        });
    declare_command_capabilities(I.commands, {{"water.sample", capability_sets::reads()}});
}

}  // namespace fa
