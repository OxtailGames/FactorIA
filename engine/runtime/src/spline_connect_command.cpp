// spline.connect (docs/modeling/MODELING_SPLINES.md, "Junctions"): snaps the ends of several splines to one point and adds the SplineJunction
// that fills the gap. The roads are cut back and the surface is built by the system of fa/runtime/spline_mesh_system.h.
#include <algorithm>
#include <cmath>
#include <format>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_junction.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

struct ConnectArm {
    Entity entity = kNullEntity;
    std::string id;
    bool atEnd = false;
    bool autoEnd = false;
    std::size_t index = 0;  // the point that moves
    Vec3 world{};           // where it is now
};

[[noreturn]] void fail(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", message, hint);
}

Vec3 read_point(const Json& j, const char* what) {
    if (!j.is_array() || j.size() != 3 || !j[0].is_number() || !j[1].is_number() || !j[2].is_number())
        fail(std::string("`") + what + "` must be [x, y, z] in world metres", "Example: \"point\": [10, 0, 5].");
    return {float(j[0].get<double>()), float(j[1].get<double>()), float(j[2].get<double>())};
}

}  // namespace

void register_spline_connect_command(Engine& /*engine*/, Engine::Impl& I) {
    I.commands.add(
        {"spline.connect", "Join the ends of 2 to 6 splines at one point and add the junction that fills the gap.",
         "Moves one end of each named spline (the first or the last point) to one point, creates an entity with a "
         "SplineJunction that names them "
         "(the engine then builds the rounded surface and cuts every SplineMesh on those splines back, "
         "docs/modeling/MODELING_SPLINES.md, "
         "\"Junctions\"). `splines`: a list of ids or names, or of {\"spline\", \"end\": \"start\"|\"end\"|\"auto\"}. "
         "`end` auto (default) takes "
         "the end nearest to `point`; without `point` every end must be named, and the point is the mean of the named "
         "ends. A spline end that "
         "is more than `maxMove` metres (default 20) from the point is refused, so a wrong name does not drag a road "
         "across the map. "
         "Result: {junction, point, arms:[{spline, end, moved}]}. Example: spline.connect {\"splines\": [{\"spline\": "
         "\"north\", \"end\": "
         "\"end\"}, {\"spline\": \"east\", \"end\": \"start\"}, \"south\"], \"point\": [0, 0, 0], \"cornerRadius\": 3}",
         parse_schema(R"({"type":"object","required":["splines"],"properties":{
               "splines":{"type":"array","description":"2 to 6 roads: ids or names of entities with a Spline, or {\"spline\": id, \"end\": \"start\"|\"end\"|\"auto\"}."},
               "point":{"type":"array","description":"[x, y, z] world position of the junction. Default: the mean of the named ends (every end must then be named)."},
               "maxMove":{"type":"number","minimum":0,"description":"The farthest, in metres, an end may be moved. Default 20."},
               "cornerRadius":{"type":"number","minimum":0,"description":"Radius of the rounded corners, metres. Default 2."},
               "id":{"type":"string","description":"Id of the junction entity. Default: Junction, Junction2, ..."}}})"),
         false, "scene"},
        [&I](const Json& a) {
            World& w = I.world;
            const TypeInfo* sjType = &World::type_of<SplineJunction>();
            const Json& list = a["splines"];
            if (!list.is_array() || list.size() < 2 || list.size() > std::size_t(kSplineJunctionMaxArms))
                fail(std::format("`splines` has {} entries, a junction joins 2 to {} splines",
                                 list.is_array() ? list.size() : 0, kSplineJunctionMaxArms),
                     "Name at least two splines, e.g. {\"splines\": [\"roadA\", \"roadB\"], \"point\": [0, 0, 0]}.");

            std::vector<std::string> names;
            for (Entity e : w.entities_with(&World::type_of<Spline>()))
                if (w.alive(e)) names.push_back(w.id_of(e));

            bool havePoint = a.contains("point") && !a["point"].is_null();
            Vec3 point{};
            if (havePoint) point = read_point(a["point"], "point");
            const double maxMove =
                a.contains("maxMove") && a["maxMove"].is_number() ? a["maxMove"].get<double>() : 20.0;

            std::vector<ConnectArm> arms;
            for (std::size_t i = 0; i < list.size(); ++i) {
                const std::string at = "/splines/" + std::to_string(i);
                const Json& item = list[i];
                std::string id, end = "auto";
                if (item.is_string()) {
                    id = item.get<std::string>();
                } else if (item.is_object() && item.contains("spline") && item["spline"].is_string()) {
                    id = item["spline"].get<std::string>();
                    if (item.contains("end")) {
                        if (!item["end"].is_string())
                            fail(at + "/end must be \"start\", \"end\" or \"auto\"",
                                 "Which end of the spline meets the junction.");
                        end = item["end"].get<std::string>();
                    }
                } else {
                    fail(at + " is not an id or {\"spline\", \"end\"}",
                         "Example: \"roadA\" or {\"spline\": \"roadA\", \"end\": \"end\"}.");
                }
                if (end != "start" && end != "end" && end != "auto")
                    fail(std::format("{}/end is '{}', not \"start\", \"end\" or \"auto\"", at, end),
                         did_you_mean(end, std::vector<std::string>{"start", "end", "auto"}));
                ConnectArm arm;
                arm.entity = w.find(id);
                if (arm.entity.is_null() || !w.alive(arm.entity))
                    throw CommandError("not_found",
                                       std::format("{}: no entity '{}'. {}", at, id, did_you_mean(id, names)),
                                       "Use scene.list_entities to see the ids; the entity needs a Spline component.");
                const Spline* sp = w.get<Spline>(arm.entity);
                if (!sp)
                    fail(std::format("{}: '{}' has no Spline component", at, id),
                         "Add one: scene.add_component {\"id\": \"" + w.id_of(arm.entity) +
                             "\", \"component\": \"Spline\"}.");
                if (sp->closed)
                    fail(std::format("{}: '{}' is a closed loop, it has no ends to join", at, id),
                         "Open it first (closed false) or join a spline that is open.");
                for (const WorldProblem& p : spline_problems(*sp))
                    if (p.error)
                        fail(std::format("{}: the Spline of '{}' is invalid: {}{} ({})", at, id, "/points", p.pointer,
                                         p.message),
                             p.hint);
                if (!sp->points.is_array() || sp->points.size() < 2)
                    fail(std::format("{}: the Spline of '{}' has fewer than 2 points", at, id),
                         "Add points first; a road needs a start and an end.");
                arm.id = w.id_of(arm.entity);
                arm.autoEnd = end == "auto";
                arm.atEnd = end == "end";
                if (arm.autoEnd && !havePoint)
                    fail(std::format("{}: the end of '{}' is \"auto\" and there is no `point` to measure from", at, id),
                         "Name the end (\"start\" or \"end\") of every spline, or pass `point`.");
                arms.push_back(arm);
            }

            auto end_world = [&](const ConnectArm& arm, bool atEnd) {
                const Spline* sp = w.get<Spline>(arm.entity);
                const Json& pts = sp->points;
                const Json& p = pts[atEnd ? pts.size() - 1 : 0]["position"];
                const Vec3 local{float(p[0].get<double>()), float(p[1].get<double>()),
                                 p.size() > 2 ? float(p[2].get<double>()) : 0.0f};
                return w.world_matrix(arm.entity).transform_point(local);
            };
            for (ConnectArm& arm : arms) {
                if (arm.autoEnd)
                    arm.atEnd = length(end_world(arm, true) - point) < length(end_world(arm, false) - point);
                arm.world = end_world(arm, arm.atEnd);
                arm.index = arm.atEnd ? w.get<Spline>(arm.entity)->points.size() - 1 : 0;
            }
            for (std::size_t i = 0; i < arms.size(); ++i)
                for (std::size_t j = i + 1; j < arms.size(); ++j)
                    if (arms[i].entity == arms[j].entity && arms[i].atEnd == arms[j].atEnd)
                        fail(std::format("the {} of '{}' is named twice (/splines/{} and /splines/{})",
                                         arms[i].atEnd ? "end" : "start", arms[i].id, i, j),
                             "Each end of a spline meets a junction once. Name its other end, or remove the entry.");
            if (!havePoint) {
                for (const ConnectArm& arm : arms) point = point + arm.world;
                point = point * (1.0f / float(arms.size()));
            }
            // An end that already belongs to a junction is not stolen.
            for (Entity e : w.entities_with(sjType)) {
                const SplineJunction* sj = w.alive(e) ? w.get<SplineJunction>(e) : nullptr;
                if (!sj || !sj->arms.is_array()) continue;
                for (const Json& other : sj->arms)
                    for (const ConnectArm& arm : arms)
                        if (other.is_object() && other.contains("spline") && other["spline"].is_string() &&
                            w.find(other["spline"].get<std::string>()) == arm.entity &&
                            other.value("end", std::string()) == (arm.atEnd ? "end" : "start"))
                            fail(std::format("the {} of '{}' already meets the junction '{}'",
                                             arm.atEnd ? "end" : "start", arm.id, w.id_of(e)),
                                 "Edit that junction's `arms` with scene.set_component, or destroy it first.");
            }
            for (const ConnectArm& arm : arms) {
                const double d = double(length(arm.world - point));
                if (d > maxMove)
                    fail(std::format("the {} of '{}' is {:.1f} m from the junction point, more than maxMove {} m",
                                     arm.atEnd ? "end" : "start", arm.id, d, maxMove),
                         "Check the name and the end (\"start\" or \"end\"), or raise maxMove if the road really must "
                         "move that far.");
            }

            // ---- the junction entity, then the moves
            std::string jid = a.contains("id") && a["id"].is_string() ? a["id"].get<std::string>() : std::string();
            if (jid.empty()) {
                jid = "Junction";
                for (int n = 2; !w.find(jid).is_null(); ++n) jid = "Junction" + std::to_string(n);
            } else if (!w.find(jid).is_null()) {
                fail(std::format("an entity '{}' already exists", jid), "Pick another `id`, or leave it out.");
            }
            const Entity je = w.create(jid, jid);
            w.get<Transform>(je)->position = point;
            SplineJunction& sj = w.add<SplineJunction>(je);
            if (a.contains("cornerRadius") && a["cornerRadius"].is_number())
                sj.cornerRadius = float(a["cornerRadius"].get<double>());
            sj.arms = Json::array();
            Json out_arms = Json::array();
            for (const ConnectArm& arm : arms) {
                Spline& sp = *w.get<Spline>(arm.entity);
                const Vec3 local = w.world_matrix(arm.entity).inverse().transform_point(point);
                Json& pos = sp.points[arm.index]["position"];
                pos = Json::array({round3(local.x), round3(local.y), pos.size() > 2 ? round3(local.z) : round3(0.0)});
                if (sp.space == SplineSpace::Space2D) pos = Json::array({round3(local.x), round3(local.y), 0.0});
                w.bump_revision(arm.entity);
                sj.arms.push_back(Json::object({{"spline", arm.id}, {"end", arm.atEnd ? "end" : "start"}}));
                out_arms.push_back(Json::object({{"spline", arm.id},
                                                 {"end", arm.atEnd ? "end" : "start"},
                                                 {"moved", round3(double(length(arm.world - point)))}}));
            }
            w.bump_revision(je);
            return Json::object({{"junction", w.id_of(je)},
                                 {"point", Json::array({round3(point.x), round3(point.y), round3(point.z)})},
                                 {"arms", out_arms}});
        });
    declare_command_capabilities(I.commands, {{"spline.connect", capability_sets::changes_state()}});
}

}  // namespace fa
