// What fills the grid of lights (light_grid.h): the Light components of the world, on screen or not, and the meshes of the
// ray tracing scene that glow. Runs only for the job whose meshes are that scene's, so with no traced effect it does not run.
#include <algorithm>
#include <cmath>
#include <vector>

#include "color_space.h"
#include "renderer_impl.h"

namespace fa {

namespace {

// The meshes RtScene::collect takes into the acceleration structure (rt_scene.cpp), without the skinned ones: the grid holds
// their triangles as they are placed, not as a pose deforms them.
bool traced_mesh(const MeshItem& mi) {
    if (!mi.mesh || !mi.mr || mi.water || mi.terrain || mi.shell || mi.baked || mi.geoCache || mi.impostor)
        return false;
    if (mi.lodFade < 0.0f && !mi.foliage) return false;
    if (mi.material && (!mi.material->buffers.empty() || !mi.material->ok)) return false;
    return !mi.mesh->placeholder;
}

void gather_glows(Assets& assets, const std::vector<MeshItem>& items, const Vec3& camera, bool linear,
                  std::vector<render::GridGlow>& out) {
    for (const MeshItem& mi : items) {
        if (!traced_mesh(mi)) continue;
        const MeshRenderer& mr = *mi.mr;
        const float strength = mr.emissiveStrength > 0.0f ? std::min(mr.emissiveStrength, 1000.0f) : 0.0f;
        if (strength == 0.0f) continue;
        const Color own = to_scene(mr.emissive, linear);
        for (std::size_t i = 0; i < mi.mesh->parts.size(); ++i) {
            const SubMesh& part = mi.mesh->parts[i];
            // A part that deforms (skin or morph targets) is not a light: the triangles of the grid are the base shape's.
            if ((mi.anim && part.skinVb.id) || (mi.morph && part.morph && part.morphTargets > 0)) continue;
            // `map` is what the emission texture gives the triangles of `geometry`.
            auto add = [&](const Color& map, const render::EmitterGeometry* geometry) {
                const Vec3 radiance{(own.r + part.emissiveFactor.r * map.r) * strength,
                                    (own.g + part.emissiveFactor.g * map.g) * strength,
                                    (own.b + part.emissiveFactor.b * map.b) * strength};
                if (!(std::max({radiance.x, radiance.y, radiance.z}) > 0.0f)) return;
                // Only with all its triangles: the path tracer weighs each point of it against the rays that find it.
                if (!geometry || geometry->triangles.empty() || !geometry->whole) return;
                const float distance = length(mi.model.transform_point((part.bmin + part.bmax) * 0.5f) - camera);
                render::GridGlow g;
                g.entity = mi.entity.bits();
                g.part = std::uint32_t(i);
                g.twoSided = part.doubleSided || (mi.material && mi.material->doubleSided);
                g.radiance = radiance;
                g.distance = std::isfinite(distance) ? distance : 1e30f;
                g.geometry = geometry;
                g.model = mi.model;
                g.mesh = mi.mesh;
                out.push_back(g);
            };
            // A voxel chunk's emission texture is the whole palette of its volume: what glows is told triangle by triangle.
            if (const std::vector<render::VoxelGlow>* glows = assets.voxel_glows(*mi.mesh, i)) {
                // All of its colours or none: a surface that is a light in part cannot be told apart at a hit.
                if (!std::all_of(glows->begin(), glows->end(),
                                 [](const render::VoxelGlow& g) { return g.geometry && g.geometry->whole; }))
                    continue;
                // Its own emission is that of the triangles no palette entry lights too, which are in none of the colours.
                if (std::max({own.r, own.g, own.b}) > 0.0f) continue;
                const std::size_t first = out.size();
                for (const render::VoxelGlow& glow : *glows) add(to_scene(glow.emission, linear), glow.geometry.get());
                for (std::size_t k = first; k < out.size(); ++k) out[k].made = std::uint32_t(out.size() - first);
                continue;
            }
            Color map{1.0f, 1.0f, 1.0f, 1.0f};
            if (part.emissiveTex) {
                const float* a = part.emissiveTex->average;
                map = to_scene(Color{a[0], a[1], a[2], 1.0f}, linear);
            }
            // The triangles are asked for only when the part glows: a mesh made at run time gets them then.
            const float brightest =
                std::max({own.r + part.emissiveFactor.r * map.r, own.g + part.emissiveFactor.g * map.g,
                          own.b + part.emissiveFactor.b * map.b});
            if (brightest > 0.0f) add(map, assets.emitter_of(*mi.mesh, i));
        }
    }
}

}  // namespace

void Renderer::Impl::collect_light_grid(World& world, const Frame& fr, const std::vector<MeshItem>& opaque,
                                        const std::vector<MeshItem>& blended) {
    render::LightGridInput& in = lightGrid.input;
    in.lights.clear();
    in.glows.clear();
    gridAtlas.clear();
    // Not on a backend without the reservoirs' kernels: nothing there would read what they alone ask for.
    const bool many = render::rt_many_lights_wanted(rtSettings) && rt_many_ready();
    if (fr.wantWorld && !fr.cam.studio)
        world.each<Light>([&](Entity e, Light& l) {
            if (!entity_active(world, e)) return;
            const Mat4 m = world.world_matrix(e);
            const Color c = to_scene(l.color, fr.linear);
            render::GridLight g;
            g.id = e.bits();
            g.color = Vec3{c.r, c.g, c.b} * l.intensity;
            g.position = m.translation();
            g.range = l.range;
            g.direction = normalize(m.transform_dir(kForward));
            g.flags = light_in_loop(l) ? render::kGridLightBaked : 0u;
            if (l.castShadows && !(qualityOn && !quality.localShadows && l.type != LightType::Directional))
                g.flags |= render::kGridLightCastsShadow;
            g.axisU = normalize(m.transform_dir(Vec3{1, 0, 0}));
            g.axisV = normalize(m.transform_dir(Vec3{0, 1, 0}));
            // The tiles of the light atlas, asked for and placed as collect_lights does (read by the hits of the full
            // kernels and by the reservoirs of localShadows "many").
            if (rtSettings.enabled && (many || rtSettings.surfaces == render::RtSurfaceDetail::Full) &&
                l.type != LightType::Area) {
                GridAtlasUse use;
                use.light = in.lights.size();
                use.cube = l.type == LightType::Point;
                if (!l.cookie.empty()) use.cookie = fs::normalize(l.cookie);
                if (!l.ies.empty() && l.type != LightType::Directional) use.ies = fs::normalize(l.ies);
                if (!use.cookie.empty() || !use.ies.empty()) gridAtlas.push_back(std::move(use));
            }
            if (l.type == LightType::Directional) {
                g.type = render::GridLightType::Directional;
                g.halfWidth =
                    1.0f / std::max(l.size.x, 0.001f);  // the cookie's scale: the size of one tile is Light.size
                g.halfHeight = 1.0f / std::max(l.size.y, 0.001f);
            } else if (l.type == LightType::Spot) {
                g.type = render::GridLightType::Spot;
                g.cosOuter = std::cos(radians(l.spotAngle));
                if (l.innerAngle > 0.0f)
                    g.cosInner = std::min(
                        std::max(std::cos(radians(std::min(l.innerAngle, l.spotAngle))), g.cosOuter + 1e-3f), 1.0f);
            } else if (l.type == LightType::Area) {
                // The same axes and half sizes as the raster's table (collect_lights).
                g.type = render::GridLightType::Area;
                g.halfWidth = std::max(l.size.x, 0.001f) * 0.5f;
                const float halfHeight = std::max(l.size.y, 0.001f) * 0.5f;
                const bool disc = l.shape == LightShape::Disc;
                g.halfHeight = disc ? g.halfWidth : halfHeight;
                g.extent = disc ? g.halfWidth * 1.06f : std::sqrt(g.halfWidth * g.halfWidth + halfHeight * halfHeight);
                g.shape = float(int(l.shape));
            } else {
                g.type = render::GridLightType::Point;
            }
            in.lights.push_back(g);
        });

    // Only the path tracer and localShadows "many" without "gi" sample what glows: without them the triangles are not
    // asked for, placed or uploaded.
    if (ptSettings.enabled || (many && rtSettings.gi == render::RtGi::Off)) {
        gather_glows(*assets, opaque, fr.cam.position, fr.linear, in.glows);
        gather_glows(*assets, blended, fr.cam.position, fr.linear, in.glows);
        // The records of the GPU scene that glow, as the items they would have been.
        if (rayRecords && rayRecords->version != glowRecordsVersion) {
            glowRecordsVersion = rayRecords->version;
            glowRecords.clear();
            // Asked of the groups first: a scene where nothing glows has no record to read.
            bool some = false;
            for (const std::uint32_t g : rayRecords->used)
                some = some || rayRecords->groups[g].mr->emissiveStrength > 0.0f;
            if (some)
                for (const render::GpuRayRecord& r : rayRecords->records) {
                    const MeshItem& group = rayRecords->groups[r.group];
                    if (!(group.mr->emissiveStrength > 0.0f)) continue;
                    MeshItem& mi = glowRecords.emplace_back(group);
                    mi.model = *r.model;
                    mi.mr = r.mr;
                    mi.entity = r.entity;
                }
        }
        if (rayRecords) gather_glows(*assets, glowRecords, fr.cam.position, fr.linear, in.glows);
    }
    gridOrigin = world.origin();
    gridCamera = fr.cam.position;
}

void Renderer::Impl::submit_light_grid() {
    lightGrid.submit(gridOrigin, gridCamera);
    const render::LightGridStats& s = lightGrid.grid.stats();
    stats.lightGridLights = int(s.lights);
    stats.lightGridEmitters = int(s.emitters);
    stats.lightGridCells = int(s.cells);
    stats.lightGridDropped = int(std::min<std::uint64_t>(s.dropped, 2147483647u));
    stats.lightGridRefused = int(s.refused);
    stats.lightGridOverCap = int(s.overCap + lightGrid.left_out());
    rtScene.mark_grid_emitters(lightGrid.input.glows);
}

}  // namespace fa
