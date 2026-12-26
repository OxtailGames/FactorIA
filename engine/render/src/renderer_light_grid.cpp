// What fills the grid of lights (light_grid.h): the Light components of the world, on screen or not, and the meshes of the
// ray tracing scene that glow. Runs only for the job whose meshes are that scene's, so with no traced effect it does not run.
#include <algorithm>
#include <cmath>
#include <tuple>
#include <vector>

#include "color_space.h"
#include "renderer_impl.h"

namespace fa {

namespace {

// A part of a mesh of the ray tracing scene that glows.
struct Glow {
    const MeshItem* item;
    const SubMesh* part;
    Vec3 radiance;
    Vec3 centre;
    float distance;  // of the part's centre to the camera
    bool twoSided;
};

// The meshes RtScene::collect takes into the acceleration structure (rt_scene.cpp), without the skinned ones: the grid holds
// their triangles as they are placed, not as a pose deforms them.
bool traced_mesh(const MeshItem& mi) {
    if (!mi.mesh || !mi.mr || mi.water || mi.terrain || mi.shell || mi.baked || mi.geoCache || mi.impostor) return false;
    if (mi.lodFade < 0.0f && !mi.foliage) return false;
    if (mi.material && (!mi.material->buffers.empty() || !mi.material->ok)) return false;
    return !mi.mesh->placeholder;
}

void gather_glows(const std::vector<MeshItem>& items, const Vec3& camera, bool linear, std::vector<Glow>& out) {
    for (const MeshItem& mi : items) {
        if (!traced_mesh(mi)) continue;
        const MeshRenderer& mr = *mi.mr;
        const float strength = mr.emissiveStrength > 0.0f ? std::min(mr.emissiveStrength, 1000.0f) : 0.0f;
        if (strength == 0.0f) continue;
        const Color own = to_scene(mr.emissive, linear);
        for (const SubMesh& part : mi.mesh->parts) {
            if (!part.emitter || part.emitter->triangles.empty() || (mi.anim && part.skinVb.id)) continue;
            Color map{1.0f, 1.0f, 1.0f, 1.0f};
            if (part.emissiveTex) {
                const float* a = part.emissiveTex->average;
                map = to_scene(Color{a[0], a[1], a[2], 1.0f}, linear);
            }
            const Vec3 radiance{(own.r + part.emissiveFactor.r * map.r) * strength,
                                (own.g + part.emissiveFactor.g * map.g) * strength,
                                (own.b + part.emissiveFactor.b * map.b) * strength};
            if (!(std::max({radiance.x, radiance.y, radiance.z}) > 0.0f)) continue;
            const Vec3 centre = mi.model.transform_point((part.bmin + part.bmax) * 0.5f);
            const float distance = length(centre - camera);
            const bool twoSided = part.doubleSided || (mi.material && mi.material->doubleSided);
            out.push_back({&mi, &part, radiance, centre, std::isfinite(distance) ? distance : 1e30f, twoSided});
        }
    }
}

}  // namespace

void Renderer::Impl::collect_light_grid(World& world, const Frame& fr, const std::vector<MeshItem>& opaque,
                                        const std::vector<MeshItem>& blended) {
    render::LightGrid& grid = lightGrid.grid;
    grid.begin();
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
            g.flags = l.mode == LightMode::Baked ? render::kGridLightBaked : 0u;
            if (l.castShadows &&
                !(qualityOn && !quality.localShadows && l.type != LightType::Directional))
                g.flags |= render::kGridLightCastsShadow;
            if (l.type == LightType::Directional) {
                g.type = render::GridLightType::Directional;
            } else if (l.type == LightType::Spot) {
                g.type = render::GridLightType::Spot;
                g.cosOuter = std::cos(radians(l.spotAngle));
                if (l.innerAngle > 0.0f)
                    g.cosInner = std::min(
                        std::max(std::cos(radians(std::min(l.innerAngle, l.spotAngle))), g.cosOuter + 1e-3f), 1.0f);
            } else if (l.type == LightType::Area) {
                // The same axes and half sizes as the raster's table (collect_lights).
                g.type = render::GridLightType::Area;
                g.axisU = normalize(m.transform_dir(Vec3{1, 0, 0}));
                g.axisV = normalize(m.transform_dir(Vec3{0, 1, 0}));
                g.halfWidth = std::max(l.size.x, 0.001f) * 0.5f;
                const float halfHeight = std::max(l.size.y, 0.001f) * 0.5f;
                const bool disc = l.shape == LightShape::Disc;
                g.halfHeight = disc ? g.halfWidth : halfHeight;
                g.extent = disc ? g.halfWidth * 1.06f : std::sqrt(g.halfWidth * g.halfWidth + halfHeight * halfHeight);
                g.shape = float(int(l.shape));
            } else {
                g.type = render::GridLightType::Point;
            }
            grid.add(g);
        });

    std::vector<Glow> glows;
    gather_glows(opaque, fr.cam.position, fr.linear, glows);
    gather_glows(blended, fr.cam.position, fr.linear, glows);
    // More than the grid takes: the nearest stay, so that moving thousands of triangles costs nothing for the others.
    int leftOut = 0;
    if (glows.size() > render::kLightGridMaxEmitters) {
        std::stable_sort(glows.begin(), glows.end(), [](const Glow& a, const Glow& b) {
            return std::tuple(a.distance, a.item->entity.bits()) < std::tuple(b.distance, b.item->entity.bits());
        });
        leftOut = int(glows.size() - render::kLightGridMaxEmitters);
        glows.resize(render::kLightGridMaxEmitters);
    }
    // The order of the draw lists follows the camera; the grid's input must not, or it would be built again as it turns.
    const auto key = [](const Glow& g) {
        return std::tuple(g.item->entity.bits(), g.part->vb.id, g.part->ibOffset, g.centre.x, g.centre.y, g.centre.z);
    };
    std::sort(glows.begin(), glows.end(), [&](const Glow& a, const Glow& b) { return key(a) < key(b); });
    std::vector<render::GridTriangle> placed;
    for (const Glow& g : glows) {
        const Mat4& m = g.item->model;
        // A mirrored transform turns the winding over, and with it the side a one-sided emitter lights.
        const bool mirrored = dot(cross(m.transform_dir({1, 0, 0}), m.transform_dir({0, 1, 0})),
                                  m.transform_dir({0, 0, 1})) < 0.0f;
        placed.clear();
        for (const render::GridTriangle& t : g.part->emitter->triangles) {
            render::GridTriangle w{m.transform_point(t.a), m.transform_point(t.b), m.transform_point(t.c), t.factor};
            if (mirrored) std::swap(w.b, w.c);
            placed.push_back(w);
        }
        grid.add_emitter(g.item->entity.bits(), g.radiance, g.twoSided, placed);
    }

    lightGrid.update(world.origin(), fr.cam.position);
    const render::LightGridStats& s = grid.stats();
    stats.lightGridLights = int(s.lights);
    stats.lightGridEmitters = int(s.emitters);
    stats.lightGridCells = int(s.cells);
    stats.lightGridDropped = int(std::min<std::uint64_t>(s.dropped, 2147483647u));
    stats.lightGridRefused = int(s.refused);
    stats.lightGridOverCap = int(s.overCap) + leftOut;
}

}  // namespace fa
