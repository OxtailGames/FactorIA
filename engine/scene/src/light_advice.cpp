#include "fa/core/features.h"
#include "fa/scene/light_advice.h"

#include <algorithm>
#include <cmath>
#include <optional>
#include <utility>

#include "fa/scene/components.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/probe_volume.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/time_of_day.h"

namespace fa {

namespace {

// The .probes file of the scene, header and directory only; nothing when there is none or it cannot be read (the checks of
// the project's files say why).
std::optional<ProbeSet> probe_directory(const World& world) {
    if (world.settings().lightmaps.empty()) return std::nullopt;
    const auto manifest = load_lightmap_manifest(world.settings().lightmaps);
    if (!manifest || manifest->probes.file.empty()) return std::nullopt;
    auto set = load_probe_directory(manifest->probes.file);
    if (!set) return std::nullopt;
    return std::move(set.value());
}

std::uint64_t probes_of(const ProbeVolumeData& v) {
    std::uint64_t n = v.chunks.empty() ? std::uint64_t(v.probe_count()) : 0u;
    for (const ProbeChunkInfo& chunk : v.chunks) n += chunk.probes;
    return n;
}

std::uint64_t blocks_of(const ProbeSet& set) {
    std::uint64_t n = 0;
    for (const ProbeVolumeData& v : set.volumes) n += probes_of(v);
    return n;
}

struct Box {
    Vec3 lo, hi;
    bool everywhere = false;
    bool meets(const Box& o) const {
        return everywhere || o.everywhere ||
               (lo.x < o.hi.x && o.lo.x < hi.x && lo.y < o.hi.y && o.lo.y < hi.y && lo.z < o.hi.z && o.lo.z < hi.z);
    }
    float distance(Vec3 p) const {
        if (everywhere) return 0.0f;
        const Vec3 d{std::max({lo.x - p.x, p.x - hi.x, 0.0f}), std::max({lo.y - p.y, p.y - hi.y, 0.0f}),
                     std::max({lo.z - p.z, p.z - hi.z, 0.0f})};
        return length(d);
    }
};

Box box_around(const World& world, Entity e, Vec3 offset, Vec3 size) {
    const Vec3 centre = world.world_matrix(e).translation() + offset;
    return Box{centre - size * 0.5f, centre + size * 0.5f, false};
}

struct Volume {
    Entity e;
    std::string id;
    Box box;
    const ProbeVolumeComponent* c = nullptr;
};

// The probes the volumes of the scene put in the pool: those of the file, and for a volume captured while the game runs
// that the file does not give (no entry, or a stale one in a world that is not streamed) those its placement gives now.
std::uint64_t volume_probes(World& world, const std::vector<Volume>& volumes, const std::optional<ProbeSet>& file) {
    std::uint64_t n = file ? blocks_of(*file) : 0;
    const auto realtime = [&](const std::string& id) {
        return std::any_of(volumes.begin(), volumes.end(),
                           [&](const Volume& v) { return v.id == id && v.c->mode == ProbeVolumeMode::Realtime; });
    };
    if (std::none_of(volumes.begin(), volumes.end(), [&](const Volume& v) { return realtime(v.id); })) return n;
    const auto specs = collect_probe_volumes(world);
    if (!specs) return n;
    const bool streamed = world.any<StreamedWorld>();
    std::vector<ProbeVolumeSpec> place;
    for (const ProbeVolumeSpec& spec : *specs) {
        if (!realtime(spec.id)) continue;
        const ProbeVolumeData* held = nullptr;
        if (file)
            for (const ProbeVolumeData& d : file->volumes)
                if (d.id == spec.id) held = &d;
        if (held && (streamed || held->hash == spec.hash)) continue;
        if (held) n -= probes_of(*held);
        place.push_back(spec);
    }
    if (place.empty()) return n;
    BakeScene scene;
    std::vector<std::vector<Vec3>> triangles;
    gather_probe_geometry(world, place, scene, triangles);
    for (std::size_t i = 0; i < place.size() && i < triangles.size(); ++i) {
        ProbePlacement placement = place[i].placement;
        placement.triangles = std::move(triangles[i]);
        if (const auto layout = place_probe_bricks(placement)) n += layout->probes.size();
    }
    return n;
}

}  // namespace

std::uint64_t baked_probe_blocks(const World& world) {
    const auto set = probe_directory(world);
    return set ? blocks_of(*set) : 0;
}

std::vector<LightAdvice> light_advice(World& world, std::uint64_t maxBlocks,
                                      std::optional<std::uint64_t> placedProbes) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return {};
    std::vector<LightAdvice> out;
    std::vector<Volume> volumes;
    if (world.any<ProbeVolumeComponent>())
        world.each<ProbeVolumeComponent>([&](Entity e, ProbeVolumeComponent& c) {
            if (!world.active_in_hierarchy(e)) return;
            Volume v{e, world.id_of(e), box_around(world, e, c.offset, c.size), &c};
            v.box.everywhere = c.fitScene;
            volumes.push_back(std::move(v));
        });
    std::sort(volumes.begin(), volumes.end(), [](const Volume& a, const Volume& b) { return a.id < b.id; });

    std::vector<std::pair<std::string, Entity>> baked;  // the lights only a bake draws
    if (world.any<Light>())
        world.each<Light>([&](Entity e, Light& l) {
            if (l.mode == LightMode::Baked && l.intensity > 0.0f && world.active_in_hierarchy(e))
                baked.emplace_back(world.id_of(e), e);
        });
    std::sort(baked.begin(), baked.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    if (!baked.empty() && world.settings().lightmaps.empty()) {
        bool groups = false;
        if (world.any<LightProbeGroup>())
            world.each<LightProbeGroup>(
                [&](Entity e, LightProbeGroup&) { groups = groups || world.active_in_hierarchy(e); });
        for (const auto& [id, e] : baked) {
            const Light& l = *std::as_const(world).get<Light>(e);
            const Vec3 at = world.world_matrix(e).translation();
            const bool reached = std::any_of(volumes.begin(), volumes.end(), [&](const Volume& v) {
                return v.c->mode == ProbeVolumeMode::Baked &&
                       (l.type == LightType::Directional || v.box.distance(at) < l.range);
            });
            if (reached || groups) continue;
            out.push_back({id,
                           "Light '" + id +
                               "' is baked, and the scene has no lightmaps and no ProbeVolume that reaches "
                               "it: it lights nothing",
                           "bake the scene (lightmap.bake), add a ProbeVolume over it and bake, or set /Light/mode to "
                           "\"realtime\" (scene.set_component)"});
        }
    }

    if (volumes.empty()) return out;
    const std::optional<ProbeSet> file = probe_directory(world);
    const bool day = preview_time_of_day(world, 12.0).has_value();
    bool hoursWithoutDay = false;
    for (const Volume& v : volumes) {
        const bool hours = v.c->hours.is_array() && !v.c->hours.empty();
        if (v.c->mode != ProbeVolumeMode::Baked) continue;
        if (hours && !day) {
            hoursWithoutDay = true;
            out.push_back({v.id, "ProbeVolume '" + v.id + "' has hours and the scene has no active TimeOfDay",
                           "add a TimeOfDay component to an entity (scene.set_component), or empty "
                           "/ProbeVolume/hours and bake again (lightmap.bake)"});
        }
        if (!hours && day && !v.c->skyOcclusion)
            out.push_back({v.id,
                           "ProbeVolume '" + v.id +
                               "' has neither hours nor sky occlusion: its light stays as baked "
                               "while the TimeOfDay goes on",
                           "set /ProbeVolume/hours (for example [6, 9, 12, 17, 20, 0]) or /ProbeVolume/skyOcclusion "
                           "true (scene.set_component), then bake again (lightmap.bake)"});
    }

    if (world.any<RealtimeGI>()) {
        std::vector<std::pair<std::string, Box>> grids;
        world.each<RealtimeGI>([&](Entity e, RealtimeGI& g) {
            if (world.active_in_hierarchy(e))
                grids.emplace_back(world.id_of(e), box_around(world, e, g.offset, g.size));
        });
        std::sort(grids.begin(), grids.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        for (const auto& [id, box] : grids)
            for (const Volume& v : volumes) {
                if (!v.box.meets(box)) continue;
                out.push_back({id,
                               "RealtimeGI '" + id + "' and ProbeVolume '" + v.id +
                                   "' cover the same space: both are "
                                   "paid for and one of them is not seen there",
                               "keep one: deactivate the entity of the RealtimeGI or set /ProbeVolume/mode to "
                               "\"realtime\" and remove the RealtimeGI (scene.set_component)"});
                break;
            }
    }

    // What the bake holds against what the scene asks now.
    bool wantsBake = false;
    for (const Volume& v : volumes) wantsBake = wantsBake || v.c->mode == ProbeVolumeMode::Baked;
    if (wantsBake && !hoursWithoutDay) {
        const auto specs = collect_probe_volumes(world);
        if (!specs) {
            out.push_back({volumes.front().id,
                           "the ProbeVolumes of the scene cannot be baked: " + specs.error().message,
                           specs.error().hint});
        } else {
            for (const ProbeVolumeSpec& spec : *specs) {
                const auto at =
                    std::find_if(volumes.begin(), volumes.end(), [&](const Volume& v) { return v.id == spec.id; });
                if (at == volumes.end() || at->c->mode != ProbeVolumeMode::Baked) continue;
                const ProbeVolumeData* held = nullptr;
                if (file)
                    for (const ProbeVolumeData& d : file->volumes)
                        if (d.id == spec.id) held = &d;
                if (!held)
                    out.push_back({spec.id, "ProbeVolume '" + spec.id + "' was never baked: it lights nothing",
                                   "bake the scene (lightmap.bake)"});
                else if (held->hash != spec.hash)
                    out.push_back({spec.id,
                                   "ProbeVolume '" + spec.id +
                                       "' is older than the scene: its geometry or its fields "
                                       "changed after the bake",
                                   "bake the scene again (lightmap.bake)"});
            }
        }
    }

    const std::uint64_t probes = placedProbes ? *placedProbes : volume_probes(world, volumes, file);
    if (probes > maxBlocks)
        out.push_back(
            {volumes.front().id,
             "the ProbeVolumes of the scene hold " + std::to_string(probes) + " probes and the GPU holds at most " +
                 std::to_string(maxBlocks) + " at once: the far parts keep coarser probes",
             "set a larger /ProbeVolume/minSpacing (scene.set_component; then lightmap.bake for a baked volume), "
             "or raise probeVolumeBlocks of the graphics preset"});
    return out;
}

}  // namespace fa
