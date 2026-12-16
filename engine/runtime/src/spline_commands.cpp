// The read commands of a Spline a game can call (fa.call): spline.info, spline.sample, spline.nearest. They share the curve cache of
// the SplineFollower system (fa/runtime/spline_follower.h), so asking for a curve every frame builds it once. Editing a spline
// (add_point, bake_mesh, ...) is authoring and lives in tools/authoring.
#include <algorithm>
#include <cmath>
#include <vector>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/spline.h"

namespace fa {

namespace {

constexpr std::size_t kMaxSamplesPerCall = 5000;  // a call answers at most this many samples (the reply is JSON)

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad_arg(const std::string& message, const std::string& hint = {}) {
    throw CommandError("invalid_argument", message, hint);
}

// Rounded to 0.1 mm / 1e-4: the last digit of a float differs between machines.
double round4(double v) { return std::round(v * 1e4) / 1e4; }
Json vec_json(Vec3 v) { return Json::array({round4(v.x), round4(v.y), round4(v.z)}); }

Json sample_json(const SplineSample& s, bool twoD) {
    Json o = Json::object({{"distance", round4(s.distance)},
                           {"position", vec_json(s.position)},
                           {"tangent", vec_json(s.tangent)},
                           {"up", vec_json(s.up)},
                           {"right", vec_json(s.right)},
                           {"width", round4(s.width)}});
    o["roll"] = twoD ? 0.0 : round4(s.roll);
    return o;
}

struct Target {
    Entity entity;
    const SplineCurve* curve = nullptr;
    bool world = false;
    Mat4 matrix;
};

bool read_space(const Json& a) {
    if (!a.contains("space")) return false;
    if (!a["space"].is_string() ||
        (a["space"].get<std::string>() != "local" && a["space"].get<std::string>() != "world"))
        bad_arg("space is " + describe_json_value(a["space"]) + ", which is not a space",
                "Use \"local\" (the spline's own space, default) or \"world\" (through the entity's Transform).");
    return a["space"].get<std::string>() == "world";
}

Target need_spline(Engine::Impl& I, const Json& a) {
    Target t;
    t.entity = need_entity(I.world, a, "entity");
    if (!I.world.get<Spline>(t.entity)) {
        std::vector<std::string> withSpline;
        I.world.each<Spline>([&](Entity e, Spline&) { withSpline.push_back(I.world.id_of(e)); });
        std::string hint = withSpline.empty()
                               ? "No entity of the scene has a Spline component; add one with scene.set_component."
                               : did_you_mean(a["entity"].get<std::string>(), withSpline);
        throw CommandError("invalid_argument", "Entity '" + I.world.id_of(t.entity) + "' has no Spline component",
                           hint);
    }
    t.world = read_space(a);
    t.curve = I.splines.curve(I.world, t.entity);
    if (!t.curve)
        throw CommandError("unavailable", "The Spline of '" + I.world.id_of(t.entity) + "' could not be read", "");
    if (t.world) t.matrix = I.world.world_matrix(t.entity);
    return t;
}

double number_arg(const Json& v, const std::string& pointer) {
    if (!v.is_number() || !std::isfinite(v.get<double>()))
        bad_arg(pointer + " must be a finite number of metres, got " + describe_json_value(v), "Example: 12.5.");
    return v.get<double>();
}

}  // namespace

void register_spline_commands(Engine&, Engine::Impl& I) {
    I.commands.add({"spline.info", "The length, shape and bounds of the Spline on an entity.",
                    "Returns {entity, length, closed, space (\"3d\" or \"2d\"), points (how many are used), bounds "
                    "{min, max}} for the "
                    "Spline component of `entity`. `length` is in the spline's own metres (a scaled entity is longer "
                    "or shorter in the "
                    "world); `bounds` is the box around the centreline, in `space` \"local\" (default) or \"world\" "
                    "(the box of the "
                    "world-space curve's corners: a rotated spline gets a looser box). Use it before spline.sample to "
                    "know the range of "
                    "`distance`. Example: spline.info {\"entity\":\"road\"}",
                    parse_schema(R"json({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id (or name) of the entity that has the Spline."},
               "space":{"type":"string","enum":["local","world"],"default":"local","description":"The space of bounds."}}})json"),
                    true, "scene"},
                   [&I](const Json& a) {
                       const Target t = need_spline(I, a);
                       SplineBounds b = spline_bounds(*t.curve);
                       if (t.world) {
                           Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
                           for (int i = 0; i < 8; ++i) {
                               const Vec3 p = t.matrix.transform_point(
                                   {i & 1 ? b.max.x : b.min.x, i & 2 ? b.max.y : b.min.y, i & 4 ? b.max.z : b.min.z});
                               lo = {std::min(lo.x, p.x), std::min(lo.y, p.y), std::min(lo.z, p.z)};
                               hi = {std::max(hi.x, p.x), std::max(hi.y, p.y), std::max(hi.z, p.z)};
                           }
                           b = {lo, hi};
                       }
                       return Json::object(
                           {{"entity", I.world.id_of(t.entity)},
                            {"length", round4(t.curve->length)},
                            {"closed", t.curve->closed},
                            {"space", t.curve->twoD ? "2d" : "3d"},
                            {"points", t.curve->pointCount},
                            {"bounds", Json::object({{"min", vec_json(b.min)}, {"max", vec_json(b.max)}})}});
                   });

    I.commands.add(
        {"spline.sample", "Places and frames along a Spline: by distance, a list of distances, or every `step` metres.",
         "Give exactly one of `distance` (a number), `distances` (a list) or `step` (metres between samples, from 0 to "
         "the "
         "end). Returns {entity, length, closed, space, samples: [{distance, position, tangent, up, right, roll, "
         "width}]}: "
         "the place, the unit direction of travel, the frame (`up` has the roll of the points applied, `right` is "
         "cross(tangent, up); in a 2d spline `up` is +Z) and the width there. A distance past the end of an open "
         "spline "
         "clamps to it, on a closed one wraps. `space` \"local\" (default) is the spline's own space; \"world\" "
         "applies the "
         "entity's Transform (the distance stays in the spline's own metres). At most 5000 samples a call. Errors name "
         "the entity that has no Spline. Example: spline.sample "
         "{\"entity\":\"road\",\"distance\":12.5,\"space\":\"world\"}",
         parse_schema(R"json({"type":"object","required":["entity"],"properties":{
               "entity":{"type":"string","description":"Id (or name) of the entity that has the Spline."},
               "distance":{"type":"number","description":"One distance along the curve, metres."},
               "distances":{"type":"array","items":{"type":"number"},"description":"Several distances, metres."},
               "step":{"type":"number","exclusiveMinimum":0,"description":"Samples every step metres from 0 (an open curve also at its end)."},
               "space":{"type":"string","enum":["local","world"],"default":"local","description":"The space of the results."}}})json"),
         true, "scene"},
        [&I](const Json& a) {
            const int given = int(a.contains("distance")) + int(a.contains("distances")) + int(a.contains("step"));
            if (given != 1)
                bad_arg(given == 0 ? "Give one of `distance`, `distances` or `step`"
                                   : "`distance`, `distances` and `step` are alternatives: give only one",
                        "Example: {\"entity\":\"road\",\"distance\":12.5} or {\"entity\":\"road\",\"step\":2}.");
            const Target t = need_spline(I, a);
            std::vector<SplineSample> samples;
            auto one = [&](double d) {
                samples.push_back(t.world ? spline_sample_world(*t.curve, t.matrix, d) : spline_sample(*t.curve, d));
            };
            if (a.contains("distance")) {
                one(number_arg(a["distance"], "/distance"));
            } else if (a.contains("distances")) {
                if (!a["distances"].is_array())
                    bad_arg("distances must be a list of numbers, got " + describe_json_value(a["distances"]),
                            "Example: \"distances\": [0, 5, 10].");
                if (a["distances"].size() > kMaxSamplesPerCall)
                    bad_arg("distances has " + std::to_string(a["distances"].size()) +
                                " entries, but a call answers at most " + std::to_string(kMaxSamplesPerCall),
                            "Ask in several calls, or use `step`.");
                for (std::size_t i = 0; i < a["distances"].size(); ++i)
                    one(number_arg(a["distances"][i], "/distances/" + std::to_string(i)));
            } else {
                const double step = number_arg(a["step"], "/step");
                if (!(step > 0.0))
                    bad_arg("step must be greater than 0, got " + std::to_string(step), "Example: \"step\": 2.");
                if (t.curve->length / step > double(kMaxSamplesPerCall))
                    bad_arg(
                        "A step of " + std::to_string(step) + " m over " + std::to_string(t.curve->length) +
                            " m is more than " + std::to_string(kMaxSamplesPerCall) + " samples",
                        "Use a step of at least " +
                            std::to_string(std::ceil(t.curve->length / double(kMaxSamplesPerCall) * 100.0) / 100.0) +
                            " m, or ask for a part of the curve with `distances`.");
                for (const SplineSample& s : spline_samples_uniform(*t.curve, step))
                    samples.push_back(t.world ? transform_spline_sample(s, t.matrix) : s);
            }
            Json list = Json::array();
            for (const SplineSample& s : samples) list.push_back(sample_json(s, t.curve->twoD));
            return Json::object({{"entity", I.world.id_of(t.entity)},
                                 {"length", round4(t.curve->length)},
                                 {"closed", t.curve->closed},
                                 {"space", t.curve->twoD ? "2d" : "3d"},
                                 {"samples", list}});
        });

    I.commands.add(
        {"spline.nearest", "The point of a Spline nearest to a point.",
         "Returns {entity, distance, position, squaredDistance} for the point of the curve nearest to `point` ([x, y, "
         "z], or "
         "[x, y] with z = 0; a 2d spline ignores z): `distance` along the curve, `position` on it and the squared "
         "metres "
         "between them, all in `space` \"local\" (default) or \"world\" (the point is given in the world and the "
         "Transform of "
         "the entity applied; `distance` stays in the spline's own metres). `from` and `to` (distances) look only at "
         "that "
         "part of the curve. Cheap: about log(table) steps, so call it per texel or per frame. Example: spline.nearest "
         "{\"entity\":\"road\",\"point\":[3,0,4],\"space\":\"world\"}",
         parse_schema(R"json({"type":"object","required":["entity","point"],"properties":{
               "entity":{"type":"string","description":"Id (or name) of the entity that has the Spline."},
               "point":{"type":"array","items":{"type":"number"},"minItems":2,"maxItems":3,"description":"The query point [x, y, z]."},
               "space":{"type":"string","enum":["local","world"],"default":"local","description":"The space of point and results."},
               "from":{"type":"number","description":"Look only at the curve from this distance on (metres)."},
               "to":{"type":"number","description":"Look only at the curve up to this distance (metres)."}}})json"),
         true, "scene"},
        [&I](const Json& a) {
            const Json& p = a["point"];
            if (!p.is_array() || (p.size() != 2 && p.size() != 3))
                bad_arg("point must be [x, y, z] (or [x, y]), got " + describe_json_value(p),
                        "Example: \"point\": [3, 0, 4].");
            float v[3] = {0, 0, 0};
            for (std::size_t i = 0; i < p.size(); ++i) {
                const double d = number_arg(p[i], "/point/" + std::to_string(i));
                if (std::fabs(d) > 1e7)
                    bad_arg("/point/" + std::to_string(i) + " is " + std::to_string(d) + ", beyond +-10000000",
                            "Use metres.");
                v[i] = float(d);
            }
            double from = 0.0, to = 0.0;
            const bool hasFrom = a.contains("from"), hasTo = a.contains("to");
            if (hasFrom) from = number_arg(a["from"], "/from");
            if (hasTo) to = number_arg(a["to"], "/to");
            const Target t = need_spline(I, a);
            Vec3 q{v[0], v[1], v[2]};
            if (t.world) {
                q = t.matrix.inverse().transform_point(q);
                if (!std::isfinite(q.x) || !std::isfinite(q.y) || !std::isfinite(q.z))
                    bad_arg("The Transform of '" + I.world.id_of(t.entity) + "' cannot be inverted (a scale of 0)",
                            "Use space \"local\", or give the entity a non-zero scale.");
            }
            SplineNearest n = spline_nearest(*t.curve, q, hasFrom ? from : 0.0, hasTo ? to : t.curve->length);
            double sq = n.squaredDistance;
            if (t.world) {
                n.position = t.matrix.transform_point(n.position);
                const Vec3 d{float(v[0]) - n.position.x, float(v[1]) - n.position.y, float(v[2]) - n.position.z};
                sq = double(d.x) * d.x + double(d.y) * d.y + double(d.z) * d.z;
                if (t.curve->twoD) sq = double(d.x) * d.x + double(d.y) * d.y;
            }
            return Json::object({{"entity", I.world.id_of(t.entity)},
                                 {"distance", round4(n.distance)},
                                 {"position", vec_json(n.position)},
                                 {"squaredDistance", round4(sq)}});
        });

    declare_command_capabilities(I.commands, {
                                                 {"spline.info", capability_sets::reads()},
                                                 {"spline.sample", capability_sets::reads()},
                                                 {"spline.nearest", capability_sets::reads()},
                                             });
}

}  // namespace fa
