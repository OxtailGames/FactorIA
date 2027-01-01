#include "fa/core/features.h"
#include "fa/scene/probe_volume_world.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <utility>

#include "fa/core/image_float.h"
#include "fa/scene/camera_mask.h"
#include "fa/scene/components.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_relief.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

struct Hasher {
    std::uint64_t h = kLightmapHashSeed;
    void i(std::int64_t v) { h = lightmap_hash_bytes(h, &v, sizeof v); }
    // To a tenth of a millimetre: a rounding in the last digit changes nothing.
    void f(float v) { i(std::isfinite(v) && std::fabs(v) < 1e12f ? std::int64_t(std::llround(double(v) * 1e4)) : 0); }
    void v3(Vec3 v) {
        f(v.x);
        f(v.y);
        f(v.z);
    }
    void s(const std::string& t) {
        i(std::int64_t(t.size()));
        h = lightmap_hash_bytes(h, t.data(), t.size());
    }
};

bool moves(World& world, Entity e) {
    for (Entity at = e; !at.is_null(); at = world.parent(at))
        if (const RigidBody3D* body = world.get<RigidBody3D>(at); body && body->type != BodyType::Static) return true;
    return false;
}

Error at(const std::string& id, const Error& e) { return make_error("entity '" + id + "': " + e.message, e.hint); }

// The box of a volume that does not fit the scene, as RealtimeGI: `size` metres around the entity's world position plus
// `offset`, along the world axes. The entity's rotation and scale do not change it.
bool world_box(World& world, Entity e, const ProbeVolumeComponent& v, ProbePlacement& out) {
    const float size[3] = {v.size.x, v.size.y, v.size.z};
    for (float s : size)
        if (!std::isfinite(s) || !(s > 0)) return false;
    const Vec3 centre = world.world_matrix(e).transform_point(Vec3{}) + v.offset;
    const Vec3 lo = centre - v.size * 0.5f;
    const Vec3 hi = centre + v.size * 0.5f;
    for (float x : {lo.x, lo.y, lo.z, hi.x, hi.y, hi.z})
        if (!std::isfinite(x)) return false;
    out.boxMin = lo;
    out.boxMax = hi;
    return true;
}

Result<std::vector<float>> hours_of(const Json& value) {
    std::vector<float> out;
    if (value.is_null()) return out;
    if (!value.is_array())
        return make_error("/ProbeVolume/hours must be an array of hours", "for example [6, 9, 12, 17, 20, 0]");
    if (value.size() > kMaxProbeHours)
        return make_error("/ProbeVolume/hours lists " + std::to_string(value.size()) + " hours, over the limit of " +
                              std::to_string(kMaxProbeHours),
                          "keep the hours where the light changes most: morning, noon, evening and night");
    for (std::size_t i = 0; i < value.size(); ++i) {
        const std::string where = "/ProbeVolume/hours/" + std::to_string(i);
        const double h = value[i].is_number() ? value[i].get<double>() : -1.0;
        if (!(h >= 0.0 && h < 24.0))
            return make_error(where + " is not an hour from 0 to under 24", "midnight is 0, half past five is 17.5");
        out.push_back(float(h));
    }
    std::sort(out.begin(), out.end());
    if (std::adjacent_find(out.begin(), out.end()) != out.end())
        return make_error("/ProbeVolume/hours lists an hour twice", "list each hour once");
    return out;
}

struct StaticMesh {
    std::string id, mesh;
    Entity entity;
    Mat4 world;
    bool receiver = false;
    bool castShadows = false;
    std::optional<clusters::Key> relief;  // of a mesh a displacement map moves
};

// What a mesh holds as a number, for `stale`: its positions and triangles, to a tenth of a millimetre. The loader keeps the
// geometry, so a file is read again only when it changed on disk. 0 for one it cannot read (a script's, a missing file).
std::uint64_t content_of(const MeshGeometry& g) {
    Hasher h;
    h.i(std::int64_t(g.positions.size()));
    for (const Vec3& p : g.positions) h.v3(p);
    for (std::uint32_t i : g.indices) h.i(std::int64_t(i));
    return h.h;
}

// A displaced mesh: what it is made from, never its triangles, which a cache may or may not hold.
std::uint64_t key_content(const clusters::Key& key) {
    Hasher h;
    for (const std::uint8_t byte : key) h.i(std::int64_t(byte));
    return h.h;
}

// content_of, once per geometry object: the loader hands out the same one until the file changes, and hashing millions of
// triangles takes tens of milliseconds on the thread that draws.
std::uint64_t mesh_content(const std::string& mesh, const ImportLimits& limits) {
    const auto g = load_mesh_geometry(mesh, limits);
    if (!g) return 0;
    const std::shared_ptr<const MeshGeometry> geometry = g.value();
    static std::mutex mutex;
    static std::map<std::weak_ptr<const MeshGeometry>, std::uint64_t, std::owner_less<>> known;
    {
        const std::lock_guard lock(mutex);
        if (const auto it = known.find(geometry); it != known.end()) return it->second;
    }
    const std::uint64_t content = content_of(*geometry);
    const std::lock_guard lock(mutex);
    std::erase_if(known, [](const auto& entry) { return entry.first.expired(); });
    known.emplace(geometry, content);
    return content;
}

}  // namespace

Result<std::vector<ProbeVolumeSpec>> collect_probe_volumes(World& world, displacement::Wait wait) {
    if (!feature_on(player_features(), Feature::Lighting3D))
        return feature_unavailable_error("ProbeVolume", Feature::Lighting3D, "the ProbeVolume components");
    std::vector<std::pair<std::string, Entity>> volumes;
    world.each<ProbeVolumeComponent>([&](Entity e, ProbeVolumeComponent&) {
        if (world.active_in_hierarchy(e)) volumes.emplace_back(world.id_of(e), e);
    });
    std::vector<ProbeVolumeSpec> out;
    if (volumes.empty()) return out;
    std::sort(volumes.begin(), volumes.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    if (volumes.size() > kMaxProbeVolumes)
        return make_error("the scene has " + std::to_string(volumes.size()) + " active ProbeVolume components, over " +
                              std::to_string(kMaxProbeVolumes),
                          "one volume with fitScene covers a whole level; delete or switch off the extra ones");

    // The static meshes, once: the ones a volume's light is for, and the ones that only block it.
    std::vector<StaticMesh> meshes;
    world.each<MeshRenderer>([&](Entity e, MeshRenderer& mr) {
        if (!world.active_in_hierarchy(e) || !mr.contributeGI) return;
        const bool receiver = mr.receiveGI && !mr.unlit;
        if (!receiver && !mr.castShadows) return;
        if (moves(world, e)) return;
        std::string mesh = mr.mesh.empty() ? std::string("cube") : mr.mesh;
        // A displaced mesh is another surface: the pair's name stands for it.
        const auto relief = displacement::relief_key(world, mr, wait);
        if (relief) mesh = displacement::name_of(*displacement::settings_of(mr));
        meshes.push_back({world.id_of(e), std::move(mesh), e, world.world_matrix(e), receiver, mr.castShadows, relief});
    });
    std::sort(meshes.begin(), meshes.end(), [](const StaticMesh& a, const StaticMesh& b) { return a.id < b.id; });

    std::map<std::string, std::uint64_t> content;  // by mesh: each is hashed once
    for (const StaticMesh& m : meshes)
        if (const auto [at, isNew] = content.try_emplace(m.mesh, 0); isNew)
            at->second = m.relief ? key_content(*m.relief) : mesh_content(m.mesh, world.import_limits());

    const bool hasDay = preview_time_of_day(world, 12.0).has_value();
    for (const auto& [id, e] : volumes) {
        const ProbeVolumeComponent& v = *world.get<ProbeVolumeComponent>(e);
        ProbeVolumeSpec s;
        s.id = id;
        auto levels = probe_volume_levels(v.minSpacing, v.maxSpacing);
        if (!levels) return at(id, levels.error());
        if (!(v.density >= 0.0f && v.density <= 8.0f))
            return at(id, make_error("/ProbeVolume/density must be 0 to 8 cells", "1 is usual"));
        if (!(v.intensity >= 0.0f && v.intensity <= 16.0f))
            return at(id, make_error("/ProbeVolume/intensity must be 0 to 16", "1 is the light as baked"));
        if (!(v.bounce >= 0.0f && v.bounce <= 1.0f))
            return at(id, make_error("/ProbeVolume/bounce must be 0 to 1", "1 keeps every bounce"));
        if (!(v.backfaceTolerance >= 0.02f && v.backfaceTolerance <= 0.9f))
            return at(id, make_error("/ProbeVolume/backfaceTolerance must be 0.02 to 0.9", "0.25 is usual"));
        if (!(v.maxDistance >= 1.0f && v.maxDistance <= 1000.0f))
            return at(id, make_error("/ProbeVolume/maxDistance must be 1 to 1000 metres", "30 suits rooms"));
        for (const auto& [tags, field] : {std::pair<const Json&, const char*>{v.showTags, "showTags"},
                                          std::pair<const Json&, const char*>{v.hideTags, "hideTags"}}) {
            if (tags.is_null()) continue;
            if (const std::string problem = camera_tags_problem(tags, field); !problem.empty())
                return at(id,
                          make_error("/ProbeVolume/" + problem.substr(problem.find(field)),  // the helper names Camera
                                     "a list of entity tags, for example [\"level\"]"));
        }
        auto hours = hours_of(v.hours);
        if (!hours) return at(id, hours.error());
        s.hours = std::move(hours.value());
        if (!s.hours.empty() && !hasDay)
            return at(id, make_error("/ProbeVolume/hours needs a day to bake, and the scene has no active TimeOfDay "
                                     "component",
                                     "add one (component.set {\"component\":\"TimeOfDay\", ...}) or empty the hours"));

        s.placement.minSpacing = v.minSpacing;
        s.placement.maxSpacing = v.maxSpacing;
        s.placement.density = v.density;
        s.placement.fitReceivers = v.fitScene;
        if (!v.fitScene && !world_box(world, e, v, s.placement))
            return at(id, make_error("/ProbeVolume/size must be finite and above 0 on every axis",
                                     "set the size of the box, or fitScene true to cover the scene"));
        s.bake.bounce = v.bounce;
        s.bake.backfaceTolerance = v.backfaceTolerance;
        s.bake.maxDistance = v.maxDistance;
        s.bake.skySeparate = v.skyOcclusion;
        s.intensity = v.intensity;

        const CameraMask mask(camera_tag_list(v.showTags), camera_tag_list(v.hideTags));
        Hasher h;
        h.f(v.minSpacing);
        h.f(v.maxSpacing);
        h.f(v.density);
        h.i(v.fitScene);
        if (!v.fitScene) {
            h.v3(s.placement.boxMin);
            h.v3(s.placement.boxMax);
        }
        h.f(v.bounce);
        h.f(v.backfaceTolerance);
        h.f(v.maxDistance);
        h.i(v.skyOcclusion);
        h.i(std::int64_t(s.hours.size()));
        for (float hour : s.hours) h.f(hour);
        for (const StaticMesh& m : meshes) {
            const bool mine = m.receiver && mask.draws(world, m.entity);
            if (mine) s.receivers.push_back(m.id);
            h.s(m.id);
            h.s(m.mesh);
            h.i(std::int64_t(content.at(m.mesh)));
            h.i(m.castShadows);
            for (float x : m.world.m) h.f(x);
            h.i(mine);
        }
        s.hash = h.h;
        out.push_back(std::move(s));
    }
    return out;
}

std::vector<ProbeGeometrySource> probe_geometry_sources(World& world, displacement::Wait wait) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return {};
    // By id: the receivers of a spec are ids.
    std::vector<std::pair<std::string, Entity>> meshes;
    world.each<MeshRenderer>([&](Entity e, MeshRenderer& mr) {
        if (!world.active_in_hierarchy(e) || !mr.contributeGI) return;
        if (!(mr.receiveGI && !mr.unlit) && !mr.castShadows) return;
        if (moves(world, e)) return;
        meshes.emplace_back(world.id_of(e), e);
    });
    std::sort(meshes.begin(), meshes.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    const ImportLimits& limits = world.import_limits();
    std::vector<ProbeGeometrySource> out;
    out.reserve(meshes.size());
    for (const auto& [id, e] : meshes) {
        const MeshRenderer& mr = *world.get<MeshRenderer>(e);
        ProbeGeometrySource s;
        s.relief = displacement::relief_source(world, mr, wait);
        if (!s.relief) {
            auto loaded = load_mesh_geometry(mr.mesh.empty() ? std::string("cube") : mr.mesh, limits);
            if (!loaded) continue;  // a script's mesh or a missing file: the bake does not see it either
            s.mesh = std::move(loaded.value());
        }
        s.id = id;
        s.world = world.world_matrix(e);
        s.castsShadow = mr.castShadows;
        out.push_back(std::move(s));
    }
    return out;
}

void expand_probe_geometry(const std::vector<ProbeGeometrySource>& sources, const std::vector<ProbeVolumeSpec>& volumes,
                           BakeScene& scene, std::vector<std::vector<Vec3>>& triangles) {
    scene = BakeScene{};
    triangles.assign(volumes.size(), {});
    for (const ProbeGeometrySource& source : sources) {
        const Mat4& m = source.world;
        const std::vector<Vec3>& positions = source.relief ? source.relief->positions : source.mesh->positions;
        BakeMesh out;
        out.name = source.id;
        out.positions.reserve(positions.size());
        for (const Vec3& p : positions) out.positions.push_back(m.transform_point(p));
        out.indices = source.relief ? source.relief->indices : source.mesh->indices;
        // Front faces as drawn: a mirrored node of the model and a mirrored entity each turn the winding round.
        const bool flipped = mirrors_winding(m);
        std::size_t range = 0;
        for (std::size_t i = 0; i + 2 < out.indices.size(); i += 3) {
            bool mirrored = false;
            if (source.mesh) {
                const auto& ranges = source.mesh->mirrored;
                while (range < ranges.size() && i >= ranges[range].second) ++range;
                mirrored = range < ranges.size() && i >= ranges[range].first;
            }
            if (mirrored != flipped) std::swap(out.indices[i + 1], out.indices[i + 2]);
        }
        out.atlas = -1;
        out.castsShadow = source.castsShadow;
        for (std::size_t v = 0; v < volumes.size(); ++v) {
            if (!std::binary_search(volumes[v].receivers.begin(), volumes[v].receivers.end(), source.id)) continue;
            triangles[v].reserve(triangles[v].size() + out.indices.size());
            for (std::uint32_t i : out.indices)
                if (i < out.positions.size()) triangles[v].push_back(out.positions[i]);
        }
        scene.meshes.push_back(std::move(out));
    }
}

void gather_probe_geometry(World& world, const std::vector<ProbeVolumeSpec>& volumes, BakeScene& scene,
                           std::vector<std::vector<Vec3>>& triangles, displacement::Wait wait) {
    expand_probe_geometry(probe_geometry_sources(world, wait), volumes, scene, triangles);
}

std::vector<ProbeVolumeRead> probe_volume_reads(World& world, const std::vector<ProbeVolumeData>& volumes,
                                                ProbeSkyCache* cache) {
    std::vector<const ProbeVolumeData*> refs(volumes.size());
    for (std::size_t i = 0; i < volumes.size(); ++i) refs[i] = &volumes[i];
    return probe_volume_reads(world, refs, cache);
}

std::vector<ProbeVolumeRead> probe_volume_reads(World& world, const std::vector<const ProbeVolumeData*>& volumes,
                                                ProbeSkyCache* cache) {
    std::vector<ProbeVolumeRead> out(volumes.size());
    if (volumes.empty()) return out;
    const SceneSettings& ss = world.settings();
    const std::optional<float> hour = present_time_of_day(world);
    std::map<std::string, const ProbeVolumeComponent*> present;
    world.each<ProbeVolumeComponent>([&](Entity e, ProbeVolumeComponent& c) {
        if (world.active_in_hierarchy(e)) present.emplace(world.id_of(e), &c);
    });
    ProbeSkyCache once;  // without a cache of the caller, two volumes under one sky still share the work
    ProbeSkyCache& skies = cache ? *cache : once;
    std::vector<ProbeSkyCache::Entry> used;  // the next contents of the cache
    for (std::size_t i = 0; i < volumes.size(); ++i) {
        const ProbeVolumeData& v = *volumes[i];
        ProbeVolumeRead& read = out[i];
        const auto it = present.find(v.id);
        if (it == present.end()) {
            read.enabled = false;
            continue;
        }
        const float intensity = it->second->intensity;
        read.intensity = std::isfinite(intensity) ? std::max(0.0f, intensity) : 1.0f;
        if (hour) read.hours = probe_hour_blend(v.hours, *hour);
        if (!v.skySeparate) continue;
        auto rgb = [&](const Color& c) {
            auto one = [&](float x) {
                return std::isfinite(x) ? std::max(0.0f, v.linear ? srgb_to_linear(x) : x) : 0.0f;
            };
            return Vec3{one(c.r), one(c.g), one(c.b)};
        };
        if (v.skySource == ProbeSkySource::None) continue;  // no sky: the table stays zero
        ProbeSkyCache::Entry want;
        want.source = v.skySource;
        want.linear = v.linear;
        BakeSky flat;
        ShL2 environment;
        if (v.skySource == ProbeSkySource::Environment) {
            // The picture is the one of the bake (its SH is in the file), at the present intensity.
            const float k = std::isfinite(ss.environmentIntensity) ? std::max(0.0f, ss.environmentIntensity) : 1.0f;
            for (std::size_t n = 0; n < 9; ++n) {
                environment.c[n] = v.bakedSky.c[n] * k;
                want.key[3 * n] = environment.c[n].x;
                want.key[3 * n + 1] = environment.c[n].y;
                want.key[3 * n + 2] = environment.c[n].z;
            }
        } else {
            if (v.skySource == ProbeSkySource::Ambient) {
                flat.zenith = flat.horizon = flat.ground = rgb(ss.ambientLight);
            } else {
                flat.zenith = rgb(ss.skyColor);
                flat.horizon = rgb(ss.horizonColor);
                flat.ground = flat.horizon * 0.55f;  // as lightmap.bake builds it
            }
            want.key = {flat.zenith.x, flat.zenith.y, flat.zenith.z, flat.horizon.x, flat.horizon.y, flat.horizon.z};
        }
        // Bytes, not values: a NaN of a damaged file must not make every frame a new sky.
        auto same = [&](const ProbeSkyCache::Entry& e) {
            return e.source == want.source && e.linear == want.linear &&
                   std::memcmp(e.key.data(), want.key.data(), sizeof(float) * want.key.size()) == 0;
        };
        if (const auto done = std::find_if(used.begin(), used.end(), same); done != used.end()) {
            read.sky = done->transfer;
            continue;
        }
        if (const auto kept = std::find_if(skies.entries.begin(), skies.entries.end(), same);
            kept != skies.entries.end()) {
            want.transfer = kept->transfer;
        } else {
            want.transfer =
                probe_sky_transfer(v.skySource == ProbeSkySource::Environment ? environment : probe_sky_sh(flat));
            ++skies.computed;
        }
        read.sky = want.transfer;
        used.push_back(want);
    }
    skies.entries = std::move(used);
    return out;
}

}  // namespace fa
