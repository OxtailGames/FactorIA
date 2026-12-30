// The ProbeVolumes in mode realtime, as the world has them (renderer_pv_live.h; the parts without a world:
// probe_volume_live.cpp). A world without a realtime ProbeVolume costs one walk of its ProbeVolume components a frame.
#include "renderer_pv_live.h"

#include <algorithm>
#include <new>
#include <bit>
#include <cmath>
#include <functional>
#include <initializer_list>

#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/world.h"

namespace fa::render {
namespace {

struct Hash {
    std::uint64_t h = kLightmapHashSeed;
    void u(std::uint64_t v) { h = lightmap_hash_bytes(h, &v, sizeof v); }
    // To a tenth of a millimetre, so a rounding in the last digit is no change.
    void f(double v) {
        u(std::uint64_t(std::isfinite(v) && std::fabs(v) < 1e12 ? std::int64_t(std::llround(v * 1e4)) : 0));
    }
    void c(const Color& v) {
        f(double(v.r));
        f(double(v.g));
        f(double(v.b));
    }
    void s(const std::string& t) {
        u(t.size());
        h = lightmap_hash_bytes(h, t.data(), t.size());
    }
    // The world matrix, its translation in the baked world's coordinates (a rebase of the origin is no change).
    void at(const Mat4& m, const DVec3& origin) {
        for (int i = 0; i < 12; ++i) f(double(m.m[i]));
        f(double(m.m[12]) + origin.x);
        f(double(m.m[13]) + origin.y);
        f(double(m.m[14]) + origin.z);
    }
};

Vec3 baked(Vec3 p, const DVec3& origin) {
    return Vec3{float(double(p.x) + origin.x), float(double(p.y) + origin.y), float(double(p.z) + origin.z)};
}

// The fields of a MeshRenderer that change what a capture draws. Raw bits: a change too small for the cause's hash costs
// one walk. Cheap, and it allocates nothing: it runs for thousands of meshes a frame.
std::uint64_t mesh_fields(const MeshRenderer& r) {
    const std::hash<std::string> text;
    std::uint64_t h = text(r.mesh);
    auto mix = [&](std::uint64_t v) { h = (h ^ v) * 0x100000001b3ull; };
    mix(text(r.material));
    mix(text(r.texture));
    for (const float v : {r.color.r, r.color.g, r.color.b, r.color.a, r.tint.r, r.tint.g, r.tint.b, r.emissive.r,
                          r.emissive.g, r.emissive.b, r.emissiveStrength})
        mix(std::bit_cast<std::uint32_t>(v));
    mix(r.castShadows ? 1u : 0u);
    return h;
}

PvCause box_cause(const Hash& h, Vec3 at, float reach, bool global) {
    return PvCause{h.h, at - Vec3{reach, reach, reach}, at + Vec3{reach, reach, reach}, global};
}

void gone_with_the_origin(BakeScene& scene, std::vector<std::vector<Vec3>>& triangles, const DVec3& origin) {
    if (origin.x == 0.0 && origin.y == 0.0 && origin.z == 0.0) return;
    for (BakeMesh& m : scene.meshes)
        for (Vec3& p : m.positions) p = baked(p, origin);
    for (std::vector<Vec3>& t : triangles)
        for (Vec3& p : t) p = baked(p, origin);
}

}  // namespace

const PvSet& PvLive::volumes(World& world, const LightmapSetAsset* file, bool capable, bool exact,
                             displacement::Wait reliefs) {
    // The realtime components, and what their placement depends on besides the geometry of the scene.
    Hash scene;
    bool any = false;
    if (world.any<ProbeVolumeComponent>()) {
        world.each<ProbeVolumeComponent>([&](Entity e, ProbeVolumeComponent& c) {
            if (c.mode != ProbeVolumeMode::Realtime || !world.active_in_hierarchy(e)) return;
            any = true;
            scene.u(e.bits());
            scene.f(double(c.minSpacing));
            scene.f(double(c.maxSpacing));
            scene.f(double(c.density));
            scene.f(double(c.backfaceTolerance));
            scene.f(double(c.maxDistance));
            scene.u(c.fitScene ? 1 : 0);
            if (!c.fitScene) {
                const Vec3 at = baked(world.world_matrix(e).translation(), world.origin());
                for (double v : {double(at.x), double(at.y), double(at.z), double(c.size.x), double(c.size.y),
                                 double(c.size.z), double(c.offset.x), double(c.offset.y), double(c.offset.z)})
                    scene.f(v);
            }
            for (const Json* tags : {&c.showTags, &c.hideTags}) {
                scene.u(tags->size());
                if (!tags->is_array()) continue;
                for (const Json& t : *tags)
                    if (t.is_string()) scene.s(t.get_ref<const std::string&>());
            }
        });
    }
    if (any && !capable && !warned_) {
        warned_ = true;
        FA_WARN(
            "render",
            "ProbeVolume mode realtime: this GPU cannot capture probes (it cannot blend into RGBA16F images), so the "
            "volumes show the light baked in the scene's .probes file, or else only the ambient light and the sky. "
            "Hint: bake them too (lightmap.bake), so that these devices have the file");
    }
    anyLive_ = false;
    if (!any || !capable) {
        live_.clear();
        pending_.reset();
        scene_ = 0;
        awaiting_ = false;
        lights_.clear();
        sky_.clear();
        meshes_.clear();
        look_.clear();
        meshStamp_ = 0;
        fields_.clear();
    } else {
        scene.u(reinterpret_cast<std::uintptr_t>(&world));
        scene.u(world.scene_generation());
        scene.u(file ? file->serial : 0);
        if (scene.h != scene_ && !pending_) {
            scene_ = scene.h;
            const std::uint64_t missed = displacement::reliefs_missed(world);
            restart(world, file, reliefs);
            awaiting_ = displacement::reliefs_missed(world) > missed;
        } else if (awaiting_ && !displacement::reliefs_pending(world) && !pending_) {
            // Once: what is still flat after this (a budget made it leave) stays so until the scene changes.
            awaiting_ = false;
            restart(world, file, reliefs);
        }
        if (pending_) {
            if (exact) finish();
            if (job_.done()) take();
        }
    }

    set_.file = file;
    set_.bake = file ? file->bakeSerial : 0;
    set_.volumes.clear();
    set_.live.clear();
    set_.settle.clear();
    set_.bounce.clear();
    settings_.clear();
    Hash key;
    key.u(file ? file->serial : 0);
    auto push = [&](const ProbeVolumeData* data, const Volume* from) {
        if (set_.volumes.size() >= std::size_t(kMaxProbeVolumes)) return;
        const ProbeVolumeComponent* c = nullptr;
        if (from) {
            const Entity e = world.find_by_id(from->id);
            c = e.is_null() ? nullptr : world.get<ProbeVolumeComponent>(e);
        }
        PvLiveVolume s;
        if (c) {
            s.probesPerFrame = std::clamp(c->probesPerFrame, 1, 32);
            s.resolution = c->resolution >= 32 ? 32 : 16;
            s.hysteresis = std::isfinite(c->hysteresis) ? std::clamp(c->hysteresis, 0.0f, 0.99f) : 0.9f;
            s.bounce = std::isfinite(c->bounce) ? std::clamp(c->bounce, 0.0f, 1.0f) : 1.0f;
            s.maxDistance = from->maxDistance;
            s.showTags = c->showTags;
            s.hideTags = c->hideTags;
        }
        set_.volumes.push_back(data);
        set_.live.push_back(from ? 1 : 0);
        set_.settle.push_back(from ? probe_settle_captures(s.hysteresis) : 1);
        set_.bounce.push_back(from ? s.bounce : 1.0f);
        settings_.push_back(std::move(s));
        key.u(reinterpret_cast<std::uintptr_t>(data));
        key.u(from ? 1 : 0);
        anyLive_ = anyLive_ || from != nullptr;
    };
    if (file) {
        for (const ProbeVolumeData& v : file->probes.volumes) {
            const auto it = std::find_if(live_.begin(), live_.end(), [&](const Volume& l) { return l.id == v.id; });
            if (it == live_.end())
                push(&v, nullptr);
            else if (it->fromFile)
                push(&v, &*it);
            else if (it->data)
                push(it->data.get(), &*it);
        }
    }
    for (const Volume& l : live_) {
        if (!l.data || l.fromFile) continue;
        const bool listed = file && std::any_of(file->probes.volumes.begin(), file->probes.volumes.end(),
                                                [&](const ProbeVolumeData& v) { return v.id == l.id; });
        if (!listed) push(l.data.get(), &l);
    }
    if (key.h != key_) {
        key_ = key.h;
        ++serial_;
    }
    set_.serial = serial_;
    return set_;
}

void PvLive::restart(World& world, const LightmapSetAsset* file, displacement::Wait reliefs) {
    const std::uint64_t missed = displacement::reliefs_missed(world);
    const auto specs = collect_probe_volumes(world, reliefs);
    if (!specs) {
        const std::string message = specs.error().to_string();
        if (message != problem_) FA_WARN("render", "ProbeVolume mode realtime is not captured: {}", message);
        problem_ = message;
        live_.clear();
        return;
    }
    problem_.clear();
    const bool unsure = displacement::reliefs_missed(world) > missed;
    std::vector<Volume> next;
    std::vector<ProbeVolumeSpec> place;
    for (const ProbeVolumeSpec& spec : *specs) {
        const Entity e = world.find_by_id(spec.id);
        const ProbeVolumeComponent* c = e.is_null() ? nullptr : world.get<ProbeVolumeComponent>(e);
        if (!c || c->mode != ProbeVolumeMode::Realtime) continue;
        Volume v;
        v.id = spec.id;
        v.hash = spec.hash;
        v.intensity = spec.intensity;
        v.maxDistance = spec.bake.maxDistance;
        const ProbeVolumeData* baked = nullptr;
        if (file)
            for (const ProbeVolumeData& d : file->probes.volumes)
                if (d.id == spec.id) baked = &d;
        const auto old = std::find_if(live_.begin(), live_.end(), [&](const Volume& l) { return l.id == spec.id; });
        // The bricks of the file serve while they are those of the scene; a streamed set's are the only ones there are.
        v.fromFile = baked && (file->probesStreamed || baked->hash == spec.hash);
        // While a displaced mesh's key is being made the hash cannot be told: the file's light stays until it can.
        if (baked && !v.fromFile && unsure && (old == live_.end() || old->fromFile || !old->data)) v.fromFile = true;
        bool keep = false;
        if (!v.fromFile && old != live_.end() && !old->fromFile && old->data) {
            v.data = old->data;  // shown until the new placement is done
            keep = old->hash == spec.hash;
        }
        if (!v.fromFile && !keep) place.push_back(spec);
        next.push_back(std::move(v));
    }
    live_ = std::move(next);
    if (place.empty()) return;
    // What the world gives is read here; the triangles are made by the job (a displaced mesh has millions).
    auto sources = std::make_shared<std::vector<ProbeGeometrySource>>(probe_geometry_sources(world, reliefs));
    if (displacement::reliefs_missed(world) > missed)  // placed around a flat stand-in: not what the hash says
        for (Volume& l : live_)
            if (std::any_of(place.begin(), place.end(), [&](const ProbeVolumeSpec& s) { return s.id == l.id; }))
                l.hash = 0;
    const DVec3 origin = world.origin();
    for (ProbeVolumeSpec& spec : place) {
        spec.placement.boxMin = baked(spec.placement.boxMin, origin);
        spec.placement.boxMax = baked(spec.placement.boxMax, origin);
    }
    auto pending = std::make_shared<Pending>();
    pending_ = pending;
    job_ = jobs::submit("probe-placement", [pending, sources, origin, place = std::move(place)] {
        BakeScene scene;
        std::vector<std::vector<Vec3>> triangles;
        try {
            expand_probe_geometry(*sources, place, scene, triangles);
            gone_with_the_origin(scene, triangles, origin);
        } catch (const std::bad_alloc&) {
            pending->messages.push_back(
                "realtime ProbeVolumes: there is not enough memory for the triangles of the scene. Hint: simplify its "
                "meshes (for a displaced one, a larger displacementError)");
            return;
        }
        sources->clear();
        for (std::size_t i = 0; i < place.size() && i < triangles.size(); ++i) {
            const ProbeVolumeSpec& spec = place[i];
            ProbePlacement placement = spec.placement;
            placement.triangles = std::move(triangles[i]);
            auto fail = [&](const Error& e) {
                pending->messages.push_back("probe volume '" + spec.id + "': " + e.to_string());
            };
            const auto layout = place_probe_bricks(placement);
            if (!layout) {
                fail(layout.error());
                continue;
            }
            for (const std::string& w : layout->warnings)
                pending->messages.push_back("probe volume '" + spec.id + "': " + w);
            ProbeVolumeBakeSettings settings = spec.bake;
            settings.skySeparate = false;
            auto data = settle_probe_volume(scene, *layout, settings);
            if (!data) {
                fail(data.error());
                continue;
            }
            if (data->probe_count() == 0) {
                pending->messages.push_back("probe volume '" + spec.id +
                                            "': every brick is inside closed geometry, nothing is captured. Hint: "
                                            "check the box of the volume and the normals of its meshes");
                continue;
            }
            data->id = spec.id;
            data->hash = spec.hash;
            data->intensity = spec.intensity;
            data->skySeparate = false;
            pending->placed.emplace_back(spec.id, std::make_shared<const ProbeVolumeData>(std::move(*data)));
        }
    });
}

void PvLive::finish() {
    if (!pending_) return;
    if (const auto done = jobs::wait(job_); !done)
        FA_ERROR("render", "The placement of the realtime ProbeVolumes failed: {}", done.error().to_string());
}

void PvLive::take() {
    for (const std::string& m : pending_->messages) FA_WARN("render", "{}", m);
    for (Volume& l : live_) {
        if (l.fromFile) continue;
        for (const auto& [id, data] : pending_->placed)
            if (id == l.id) l.data = data;
    }
    pending_.reset();
}

bool PvLive::fields_moved(const World& world, bool exact) {
    const std::size_t count = fields_.size();
    for (std::size_t n = exact ? count : std::min(count, kMeshSlice); n > 0; --n) {
        if (cursor_ >= count) cursor_ = 0;
        const auto& [entity, hash] = fields_[cursor_++];
        const MeshRenderer* r = world.get<MeshRenderer>(entity);
        if (!r || mesh_fields(*r) != hash) return true;
    }
    return false;
}

void PvLive::changes(World& world, PvChanges& out, bool exact) {
    const DVec3& origin = world.origin();
    lightNow_.clear();
    world.each<Light>([&](Entity e, Light& l) {
        if (!world.active_in_hierarchy(e)) return;
        const Mat4 m = world.drawn_matrix(e, true);
        Hash h;
        h.at(m, origin);
        h.u(std::uint64_t(l.type));
        h.c(l.color);
        h.f(double(l.intensity));
        h.f(double(l.range));
        h.f(double(l.spotAngle));
        h.f(double(l.innerAngle));
        h.u(l.castShadows ? 1 : 0);
        h.f(double(l.size.x));
        h.f(double(l.size.y));
        const float range = std::isfinite(l.range) ? std::max(0.0f, l.range) : 0.0f;
        const bool global = l.type == LightType::Directional;
        lightNow_.emplace_back(e.bits(), box_cause(h, baked(m.translation(), origin), range, global));
    });
    lights_.update(lightNow_, out);

    const SceneSettings& ss = world.settings();
    Hash sky;
    sky.c(ss.ambientLight);
    sky.c(ss.skyColor);
    sky.c(ss.horizonColor);
    sky.c(ss.skyGroundAlbedo);
    sky.s(ss.skyMaterial);
    sky.s(ss.environmentMap);
    sky.f(double(ss.environmentIntensity));
    sky.f(double(ss.environmentRotation));
    sky.f(double(ss.skyExposure));
    sky.f(double(ss.skyTurbidity));
    sky.u(std::uint64_t(ss.skyModel));
    skyNow_.clear();
    skyNow_.emplace_back(0, PvCause{sky.h, {}, {}, true});
    sky_.update(skyNow_, out);

    // The intensity is not here: it scales the light as it is read, captured or not.
    Hash look;
    for (std::size_t i = 0; i < settings_.size() && i < set_.live.size(); ++i) {
        if (!set_.live[i]) continue;
        look.f(double(settings_[i].bounce));
        look.u(std::uint64_t(settings_[i].resolution));
    }
    lookNow_.clear();
    lookNow_.emplace_back(0, PvCause{look.h, {}, {}, true});
    look_.update(lookNow_, out);

    // The meshes are walked only when something of the world was written since the last time, or a field of one moved.
    Hash stamp;
    stamp.u(world.revision());
    stamp.u(world.hierarchy_version());
    stamp.u(world.entity_count());
    if (stamp.h == meshStamp_ && !fields_moved(world, exact)) return;
    meshStamp_ = stamp.h;
    meshNow_.clear();
    fields_.clear();
    world.each<MeshRenderer>([&](Entity e, MeshRenderer& r) {
        if (!world.active_in_hierarchy(e)) return;
        // Filled, so that the next mutable access to a Transform above it moves hierarchy_version(): a drawn pose is
        // worked out without the cache.
        (void)world.world_matrix(e);
        fields_.emplace_back(e, mesh_fields(r));
        const Mat4 m = world.drawn_matrix(e, true);
        Hash h;
        h.at(m, origin);
        h.u(world.entity_revision(e));
        h.s(r.mesh);
        h.s(r.material);
        h.s(r.texture);
        h.c(r.color);
        h.f(double(r.color.a));
        h.c(r.tint);
        h.c(r.emissive);
        h.f(double(r.emissiveStrength));
        h.u(r.castShadows ? 1 : 0);
        // Only the order of the captures comes from the box, so the mesh's own size is not read: its scale plus a metre.
        const float scale = std::fabs(m.m[0]) + std::fabs(m.m[1]) + std::fabs(m.m[2]) + std::fabs(m.m[4]) +
                            std::fabs(m.m[5]) + std::fabs(m.m[6]) + std::fabs(m.m[8]) + std::fabs(m.m[9]) +
                            std::fabs(m.m[10]);
        const float reach = std::isfinite(scale) ? 1.0f + 0.5f * scale : 1.0f;
        meshNow_.emplace_back(e.bits(), box_cause(h, baked(m.translation(), origin), reach, false));
    });
    meshes_.update(meshNow_, out);
}

void PvLive::clear() {
    set_ = PvSet{};
    settings_.clear();
    live_.clear();
    pending_.reset();
    anyLive_ = false;
    scene_ = key_ = 0;
    awaiting_ = false;
    problem_.clear();
    lights_.clear();
    sky_.clear();
    meshes_.clear();
    look_.clear();
    meshStamp_ = 0;
    fields_.clear();
    cursor_ = 0;
}

}  // namespace fa::render
