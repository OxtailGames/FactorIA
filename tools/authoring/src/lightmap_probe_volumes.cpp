#include "lightmap_probe_volumes.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <utility>

#include "fa/core/image_float.h"
#include "fa/render/lightmap_geometry.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/world.h"
#include "fa/scene/world_index.h"

namespace fa::lightmap_job {

namespace {

Vec3 hour_rgb(const Color& c, bool linear) {
    auto one = [&](float v) { return std::isfinite(v) ? std::max(0.0f, linear ? srgb_to_linear(v) : v) : 0.0f; };
    return {one(c.r), one(c.g), one(c.b)};
}

float finite_or_zero(float v) { return std::isfinite(v) ? std::max(0.0f, v) : 0.0f; }

std::string hour_text(float hour) {
    const int tenths = int(std::lround(hour * 10.0f));
    return std::to_string(tenths / 10) + "." + std::to_string(tenths % 10);
}

// Why a volume has no brick, as a sentence.
std::string empty_reason(const ProbeVolumeSpec& v, const std::map<std::string, std::size_t>& meshOf) {
    const std::string name = "probe volume '" + v.id + "'";
    if (v.receivers.empty())
        return name + " has no static mesh to light (receiveGI and contributeGI on, not unlit, not moved by a body, "
                      "passing its tags). ";
    if (std::none_of(v.receivers.begin(), v.receivers.end(),
                     [&](const std::string& id) { return meshOf.contains(id); }))
        return name + ": the geometry of its meshes cannot be read (see each one in probes.preview). ";
    const Vec3 lo = v.placement.boxMin, hi = v.placement.boxMax;
    if (!v.placement.fitReceivers)
        return std::format("{}: its box from [{:.2f}, {:.2f}, {:.2f}] to [{:.2f}, {:.2f}, {:.2f}] holds no static "
                           "geometry that receives light. ",
                           name, lo.x, lo.y, lo.z, hi.x, hi.y, hi.z);
    return name + ": the meshes it lights have no triangle with an area. ";
}

}  // namespace

Result<void> plan_probe_volumes(World& world, Plan& plan,
                                const std::unordered_map<std::uint64_t, std::size_t>& lightIndex) {
    auto volumes = collect_probe_volumes(world);
    if (!volumes) return volumes.error();
    plan.volumes = std::move(volumes.value());
    if (plan.volumes.empty()) return {};

    const SceneSettings& ss = world.settings();
    plan.linearColors = ss.colorSpace == ColorSpace::Linear;

    // The streaming cells of the world, so the probe file can be read one cell at a time.
    std::string index;
    world.each<StreamedWorld>([&](Entity e, StreamedWorld& s) {
        if (index.empty() && s.enabled && world.active_in_hierarchy(e)) index = s.world;
    });
    if (!index.empty()) {
        WorldIndexOptions options;
        options.checkFiles = false;
        auto loaded = load_world_index(index, options);
        if (loaded && loaded->dimension == WorldDimension::D3) {
            plan.cellSize = loaded->cellSize;
            plan.cellOriginX = loaded->originA;
            plan.cellOriginZ = loaded->originB;
        } else if (!loaded) {
            plan.warnings.push_back(
                "StreamedWorld.world cannot be read, so the probe volumes are written as one piece: " +
                loaded.error().message);
        }
    }

    std::vector<float> hours;
    for (const ProbeVolumeSpec& v : plan.volumes) hours.insert(hours.end(), v.hours.begin(), v.hours.end());
    std::sort(hours.begin(), hours.end());
    hours.erase(std::unique(hours.begin(), hours.end()), hours.end());
    bool driven = false;  // a light of the bake is the sun or the moon of the day
    for (float hour : hours) {
        auto day = preview_time_of_day(world, double(hour));
        if (!day)
            return make_error("ProbeVolume.hours needs an active TimeOfDay component",
                              "add one, or empty the hours of the volume");
        ProbeHourScene h;
        h.hour = hour;
        h.lights = plan.lights;
        h.sky = plan.sky;
        auto drive = [&](Entity e, Vec3 travel, const Color& color, float intensity) {
            if (e.is_null()) return;
            const auto it = lightIndex.find(e.bits());
            if (it == lightIndex.end()) return;
            driven = true;
            BakeLight& l = h.lights[it->second];
            l.direction = travel;
            l.color = hour_rgb(color, plan.linearColors);
            l.intensity = finite_or_zero(intensity);
        };
        drive(day->sun, day->sunTravel, day->values.sunColor, day->values.sunIntensity);
        drive(day->moon, day->moonTravel, day->values.moonColor, day->values.moonIntensity);
        if (plan.options.sky == SkyChoice::Ambient)
            h.sky.zenith = h.sky.horizon = h.sky.ground = hour_rgb(day->values.ambientLight, plan.linearColors);
        plan.hourScenes.push_back(std::move(h));
    }
    if (!hours.empty() && !driven)
        plan.warnings.push_back("no baked or mixed Light is the sun or the moon of the TimeOfDay, so ProbeVolume.hours "
                                "differ only in the ambient light: set TimeOfDay.sun to a directional Light with mode "
                                "mixed or baked");
    return {};
}

Result<VolumeBake> bake_probe_volumes(const Plan& plan, const BakeScene& scene, const ReportFn& report, double from,
                                      double to, std::uint64_t raysBefore, std::vector<std::string>& warnings,
                                      bool nothingElse) {
    VolumeBake out;
    std::map<std::string, std::size_t> meshOf;
    for (std::size_t i = 0; i < scene.meshes.size(); ++i) meshOf.emplace(scene.meshes[i].name, i);

    // Every layout first: it is cheap, and it says how much of the progress each volume is.
    std::vector<ProbeBrickLayout> layouts;
    std::uint64_t all = 0;
    for (const ProbeVolumeSpec& v : plan.volumes) {
        ProbePlacement placement = v.placement;
        for (const std::string& id : v.receivers) {
            const auto it = meshOf.find(id);
            if (it == meshOf.end()) continue;
            const BakeMesh& m = scene.meshes[it->second];
            for (std::uint32_t i : m.indices) placement.triangles.push_back(m.positions[i]);
        }
        auto layout = place_probe_bricks(placement);
        if (!layout) return make_error("probe volume '" + v.id + "': " + layout.error().message, layout.error().hint);
        for (const std::string& w : layout->warnings) warnings.push_back("probe volume '" + v.id + "': " + w);
        all += std::uint64_t(layout->probes.size()) * (2 + std::max<std::size_t>(1, v.hours.size()));
        layouts.push_back(std::move(layout.value()));
    }
    auto nothing = [&](const std::string& why) {
        return make_error(
            "nothing to bake: " + why + " Nothing was written.",
            "Move or enlarge the box (ProbeVolume.size and offset) or set fitScene true, and check that the "
            "static meshes it should light have receiveGI and contributeGI and pass showTags and hideTags "
            "(probes.preview shows what a volume would place).");
    };
    if (nothingElse && std::all_of(layouts.begin(), layouts.end(), [](const auto& l) { return l.probes.empty(); })) {
        std::string why;
        for (std::size_t k = 0; k < plan.volumes.size(); ++k) why += empty_reason(plan.volumes[k], meshOf);
        return nothing(why);
    }

    std::uint64_t done = 0;
    for (std::size_t k = 0; k < plan.volumes.size(); ++k) {
        const ProbeVolumeSpec& v = plan.volumes[k];
        const ProbeBrickLayout& layout = layouts[k];
        if (layout.probes.empty()) continue;
        std::vector<ProbeHourScene> hours;
        for (float hour : v.hours) {
            for (const ProbeHourScene& h : plan.hourScenes) {
                if (h.hour != hour) continue;
                hours.push_back(h);
                if (scene.sky.image.width > 0) hours.back().sky = scene.sky;  // a picture is the sky at every hour
            }
        }
        if (hours.size() != v.hours.size())
            return make_error("the bake plan lacks the light of an hour of probe volume '" + v.id + "'",
                              "Pass what plan_to_json wrote.");
        const std::uint64_t mine = std::uint64_t(layout.probes.size()) * (2 + std::max<std::size_t>(1, v.hours.size()));
        const double start = from + (to - from) * double(done) / double(std::max<std::uint64_t>(1, all));
        const double span = (to - from) * double(mine) / double(std::max<std::uint64_t>(1, all));
        std::uint64_t rays = 0;
        const BakeProgressFn progress = [&](const BakeProgress& p) {
            rays = p.rays;
            const double part = p.total > 0 ? double(p.done) / double(p.total) : 0.0;
            if (report) report("probes", start + span * part, raysBefore + out.rays + p.rays);
        };
        ProbeVolumeData data;
        auto baked = bake_probe_volume(scene, hours, layout, plan.options.settings, v.bake, progress, data);
        if (!baked) {
            if (baked.error().message == "cancelled") return baked.error();
            return make_error("probe volume '" + v.id + "': " + baked.error().message, baked.error().hint);
        }
        done += mine;
        out.rays += rays;
        if (data.probe_count() == 0) {
            warnings.push_back("probe volume '" + v.id +
                               "': every brick is inside closed geometry, nothing was baked.");
            continue;
        }
        data.id = v.id;
        data.intensity = v.intensity;
        data.hash = v.hash;
        data.linear = plan.linearColors;
        data.cellSize = plan.cellSize;
        data.cellOriginX = plan.cellOriginX;
        data.cellOriginZ = plan.cellOriginZ;
        BakeSky sky = hours.empty() ? scene.sky : hours.front().sky;
        switch (plan.options.sky) {
            case SkyChoice::Environment:
                data.skySource = ProbeSkySource::Environment;
                sky.intensity = 1.0f;  // the present environmentIntensity multiplies it when it is read
                break;
            case SkyChoice::Gradient: data.skySource = ProbeSkySource::Gradient; break;
            case SkyChoice::Ambient: data.skySource = ProbeSkySource::Ambient; break;
            case SkyChoice::None:
            case SkyChoice::Auto: data.skySource = ProbeSkySource::None; break;
        }
        data.bakedSky = probe_sky_sh(sky);
        if (data.invalid_count() > 0)
            warnings.push_back("probe volume '" + v.id + "': " + std::to_string(data.invalid_count()) + " of " +
                               std::to_string(data.probe_count()) +
                               " probes are inside geometry and too deep to move out: they light nothing.");
        out.volumes.push_back(std::move(data));
    }
    if (nothingElse && out.volumes.empty())
        return nothing("every brick of every probe volume is inside closed geometry.");
    for (const ProbeHourScene& h : plan.hourScenes)
        if (plan.options.sky == SkyChoice::Environment) {
            warnings.push_back("the sky is a picture, so it is the same at every hour of the probe volumes (hour " +
                               hour_text(h.hour) + " and on).");
            break;
        }
    return out;
}

Result<VolumeMeshGeometry> volume_mesh_geometry(const std::string& mesh) {
    VolumeMeshGeometry out;
    auto lightmap = render::lightmap_mesh_geometry(mesh);
    if (lightmap) {
        out.geo = std::move(lightmap.value());
        return out;
    }
    auto plain = load_mesh_geometry(mesh);
    if (!plain || plain.value()->indices.size() < 3) return lightmap.error();
    out.geo.positions = plain.value()->positions;
    out.geo.indices = plain.value()->indices;
    // With no normals the winding says which way a triangle faces: a mirrored node of the file turns it back.
    for (const auto& [first, end] : plain.value()->mirrored)
        for (std::size_t i = first; i + 2 < end; i += 3) std::swap(out.geo.indices[i + 1], out.geo.indices[i + 2]);
    out.noLightmap = lightmap.error().message;
    return out;
}

Result<Json> preview_probe_volumes(const Plan& plan) {
    // The world triangles of every mesh a volume places bricks around, each mesh file read once.
    std::map<std::string, const PlanMesh*> byId;
    for (const PlanMesh& m : plan.meshes) byId.emplace(m.id, &m);
    std::map<std::string, Result<VolumeMeshGeometry>> files;
    std::map<std::string, std::vector<Vec3>> triangles;
    std::vector<std::string> warnings = plan.warnings;
    Json volumes = Json::array();
    std::uint64_t allProbes = 0, allBytes = 0, allRays = 0;
    for (const ProbeVolumeSpec& v : plan.volumes) {
        ProbePlacement placement = v.placement;
        for (const std::string& id : v.receivers) {
            const auto mesh = byId.find(id);
            if (mesh == byId.end()) continue;
            auto [made, isNew] = triangles.try_emplace(id);
            if (isNew) {
                const PlanMesh& m = *mesh->second;
                auto file = files.find(m.mesh);
                if (file == files.end()) file = files.emplace(m.mesh, volume_mesh_geometry(m.mesh)).first;
                if (!file->second) {
                    warnings.push_back("entity '" + id + "' is left out: " + file->second.error().message);
                } else {
                    const render::LightmapMeshGeometry& g = file->second->geo;
                    made->second.reserve(g.indices.size());
                    for (std::uint32_t i : g.indices) made->second.push_back(m.world.transform_point(g.positions[i]));
                }
            }
            placement.triangles.insert(placement.triangles.end(), made->second.begin(), made->second.end());
        }
        auto layout = place_probe_bricks(placement);
        if (!layout) return make_error("probe volume '" + v.id + "': " + layout.error().message, layout.error().hint);
        std::vector<std::uint32_t> perLevel(std::size_t(layout->maxLevel) + 1, 0);
        for (const ProbeBrick& b : layout->bricks) ++perLevel[b.level];
        Json levels = Json::array();
        for (std::size_t l = 0; l < perLevel.size(); ++l)
            if (perLevel[l] > 0)
                levels.push_back(
                    Json::object({{"spacing", std::round(double(layout->spacing(int(l))) * 1000.0) / 1000.0},
                                  {"bricks", perLevel[l]}}));
        const std::size_t sets = std::max<std::size_t>(1, v.hours.size());
        const std::uint64_t bytes =
            probe_volume_file_bytes(layout->bricks.size(), layout->probes.size(), sets, v.bake.skySeparate);
        const std::uint64_t rays = layout->probes.empty() ? 0
                                                          : probe_volume_ray_estimate(*layout, plan.options.settings,
                                                                                      plan.lights.size(), sets);
        Json notes = Json::array();
        for (const std::string& w : layout->warnings) notes.push_back(w);
        if (layout->probes.empty())
            notes.push_back("no static geometry that receives light is in reach: nothing would be baked");
        volumes.push_back(Json::object({{"id", v.id},
                                        {"bricks", layout->bricks.size()},
                                        {"probes", layout->probes.size()},
                                        {"levels", levels},
                                        {"sets", sets},
                                        {"bytes", bytes},
                                        {"maxRays", rays},
                                        {"warnings", notes}}));
        allProbes += layout->probes.size();
        allBytes += bytes;
        allRays += rays;
    }
    Json warned = Json::array();
    for (const std::string& w : warnings) warned.push_back(w);
    return Json(Json::object({{"volumes", volumes},
                              {"probes", allProbes},
                              {"bytes", allBytes},
                              {"maxRays", allRays},
                              {"warnings", warned}}));
}

Json probe_volumes_json(const std::vector<ProbeVolumeData>& volumes) {
    Json out = Json::array();
    for (const ProbeVolumeData& v : volumes) {
        Json hours = Json::array();
        for (float h : v.hours) hours.push_back(std::round(double(h) * 100.0) / 100.0);
        out.push_back(Json::object({{"id", v.id},
                                    {"bricks", v.bricks.size()},
                                    {"probes", v.probe_count()},
                                    {"invalid", v.invalid_count()},
                                    {"moved", v.moved_count()},
                                    {"hours", hours}}));
    }
    return out;
}

}  // namespace fa::lightmap_job
