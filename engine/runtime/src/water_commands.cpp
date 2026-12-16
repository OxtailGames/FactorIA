// water.sample (docs/OUTDOORS.md, "Water"): where the surface of the Water components is at a world point, read from the same wave model
// (fa/scene/water.h) the water renderer and the buoyancy system use. It only reads the world.
// water.ripple (docs/rendering/RENDERING_3D_WATER.md, "Ripples"): asks the renderer for a ripple on a Water; it only fills the World's
// WaterRippleQueue (fa/scene/water.h), nothing physical changes.
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/core/strings.h"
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

// A finite number of the argument `key` in [lo, hi], or `fallback` when it is absent. Errors teach the range and show an example.
double ripple_number(const Json& a, const char* key, double fallback, double lo, double hi, const char* unit) {
    const auto it = a.find(key);
    if (it == a.end() || it->is_null()) return fallback;
    if (!it->is_number() || !std::isfinite(it->get<double>()) || it->get<double>() < lo || it->get<double>() > hi)
        throw CommandError(
            "invalid_argument",
            std::format("water.ripple: `{}` must be a number from {} to {}{}, got {}.", key, lo, hi, unit, it->dump()),
            std::format("Example: water.ripple {{\"position\": [4, 0, -2], \"{}\": {}}} (default {}).", key, fallback,
                        fallback));
    return it->get<double>();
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
    I.commands.add(
        {"water.ripple",
         "Make a ripple on a 3D Water at a world point: a dropped stone, a drop, a fish, an oar. Visual only.",
         "Asks the water renderer for a ripple at `position` ([x, z] or [x, y, z] in metres) of the Water that covers "
         "it (or of `entity`): a bump of `radius` metres and `strength` 0..1 (0.3 = a stone dropped from a few "
         "metres, 1 = the strongest a ripple gets) that spreads out as rings, in the next frame the camera draws that "
         "Water. It is only a picture: water.sample, Buoyancy and the physics do not see it. Result: {queued, "
         "visible, water, position, radius, strength, reason?, note}. `queued` is false (with a `reason`) when no "
         "Water covers the point, the Water has `ripples` off or 64 requests already wait. `visible` is false "
         "when this run cannot draw ripples: headless, or the graphics preset has no waterDepth (low); a GPU that "
         "cannot sample RGBA32F draws none either (the engine warns once). Example: "
         "water.ripple {\"position\": [4, 0, -2], \"radius\": 0.8, \"strength\": 0.4}",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["position"],"properties":{
               "position":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":3,
                           "description":"World point [x, z] or [x, y, z] in metres. With y, the Water that covers the point is chosen like water.sample does; without it, the highest Water that covers [x, z]."},
               "radius":{"type":"number","minimum":0.1,"maximum":6,"default":0.5,"description":"Metres: the size of the bump. 0.1..6."},
               "strength":{"type":"number","minimum":0,"maximum":1,"default":0.3,"description":"0..1: how hard it pushes the surface; 1 is the most a ripple gets (the splash of a body falling in at about 25 m/s), 0.3 a stone dropped from a few metres."},
               "entity":{"type":"string","description":"Entity (id or name) of a Water: it takes the ripple whether or not it covers `position`. Default: the Water that covers the point."}}})"),
         false, "scene",
         "The ripples live in a field of 128 x 128 cells of 25 cm (a 32 m square) around the camera: a request outside "
         "it is "
         "ignored when the frame is drawn. The renderer takes the requests of a frame at the point where it makes the "
         "splashes of the bodies; a request that waits more than half a second of the engine clock for a frame "
         "(nothing "
         "drew) is dropped. The push is strength * 0.08 m of velocity per step over the cells within `radius`, the "
         "same "
         "scale as the splash of a body (ripple_splash_amount). The same calls on the same frames give the same field "
         "(a "
         "request is applied on the frame that draws it, so another frame rate moves it by a step). Not an error: no "
         "covering Water, "
         "`ripples` false, a full queue (the result says it)."},
        [&I](const Json& a) {
            const auto it = a.find("position");
            const char* example = "Example: water.ripple {\"position\": [4, 0, -2]}.";
            if (it == a.end() || !it->is_array() || (it->size() != 2 && it->size() != 3))
                throw CommandError("invalid_argument",
                                   "water.ripple: `position` must be [x, z] or [x, y, z], the world point in metres.",
                                   example);
            double v[3] = {0, 1.0e6, 0};  // [x, z]: y high, so the highest Water that covers the point is the one
            const std::size_t n = it->size();
            for (std::size_t i = 0; i < n; ++i) {
                const Json& num = (*it)[i];
                if (!num.is_number() || !std::isfinite(num.get<double>()) || std::fabs(num.get<double>()) > 1.0e7)
                    throw CommandError(
                        "invalid_argument",
                        std::format("water.ripple: position[{}] must be a finite number of at most 10000000.", i),
                        example);
                v[n == 2 && i == 1 ? 2 : i] = num.get<double>();
            }
            const double radius =
                ripple_number(a, "radius", 0.5, double(kWaterRippleMinRadius), double(kWaterRippleMaxRadius), " m");
            const double strength = ripple_number(a, "strength", 0.3, 0.0, 1.0, "");

            Entity target = kNullEntity;
            const Water* water = nullptr;
            if (a.contains("entity") && !a["entity"].is_null()) {
                if (!a["entity"].is_string())
                    throw CommandError("invalid_argument",
                                       "water.ripple: `entity` must be the id or name of a Water entity.",
                                       "Example: water.ripple {\"position\": [4, 0, -2], \"entity\": \"lake\"}.");
                const std::string id = a["entity"].get<std::string>();
                target = I.world.find(id);
                water = target ? I.world.get<Water>(target) : nullptr;
                if (!water) {
                    std::vector<std::string> names;
                    I.world.each<Water>([&](Entity e, Water&) {
                        names.push_back(I.world.id_of(e));
                        if (!I.world.info(e).name.empty()) names.push_back(I.world.info(e).name);
                    });
                    throw CommandError(
                        "not_found",
                        std::format("water.ripple: `entity` '{}' is {}. {}", id,
                                    target ? "an entity with no Water component" : "not an entity",
                                    did_you_mean(id, names)),
                        "Pass the id or name of an entity that has a Water component, or leave `entity` out to use the "
                        "Water that covers the point.");
                }
            } else {
                const std::optional<WaterSample> s = water_sample_at(
                    std::as_const(I.world), {float(v[0]), float(v[1]), float(v[2])}, &I.buoyancy.cache(I.world));
                if (s) {
                    target = s->water;
                    water = I.world.get<Water>(target);
                }
            }
            const bool drawn = I.renderer != nullptr && I.graphicsLimits.waterDepth;
            Json r = Json::object({{"queued", false},
                                   {"visible", false},
                                   {"water", target ? Json(I.world.id_of(target)) : Json(nullptr)},
                                   {"position", Json::array({round3(v[0]), round3(v[2])})},
                                   {"radius", round3(radius)},
                                   {"strength", round3(strength)}});
            if (!water) {
                r["reason"] = "No active Water covers that point.";
                return r;
            }
            if (!water->ripples) {
                r["reason"] = "That Water has `ripples` off: it takes none.";
                return r;
            }
            WaterRippleRequest req;
            const DVec3 origin = I.world.origin();
            req.x = origin.x + v[0];
            req.z = origin.z + v[2];
            req.radius = float(radius);
            req.strength = float(strength);
            req.water = target;
            req.time = I.world.time();
            if (!water_ripple_queue(I.world).push(req)) {
                r["reason"] = std::format("{} ripple requests already wait for the next frame: ask again after it.",
                                          kWaterRippleQueueMax);
                return r;
            }
            r["queued"] = true;
            r["visible"] = drawn;
            if (!drawn)
                r["reason"] = I.renderer ? "The graphics preset draws no ripples (waterDepth is off)."
                                         : "This run has no renderer (headless): nothing draws the ripple.";
            r["note"] =
                "Drawn only in a frame where a camera draws this Water, within 16 m of the camera, on a GPU that can "
                "sample RGBA32F.";
            return r;
        });

    declare_command_capabilities(
        I.commands, {{"water.sample", capability_sets::reads()}, {"water.ripple", capability_sets::changes_state()}});
}

}  // namespace fa
