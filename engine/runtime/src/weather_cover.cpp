#include "fa/runtime/weather_cover.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <optional>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/terrain.h"
#include "fa/scene/weather.h"
#include "static_surface.h"

namespace fa {

void update_weather_cover(World& world, Physics& physics) {
    PrecipitationCover& cover = weather_store(world).precip.cover;
    if (!cover.active()) return;
    const World& cw = world;
    RaycastOptions ro;  // every layer, triggers ignored: a trigger volume is not a roof
    ro.maxHits = 32;    // a ray through a crowd of moving bodies still reaches the roof behind the first 31
    const float none = std::numeric_limits<float>::quiet_NaN();
    // A Terrain3D is a ground too, and the only one a ray cannot see where the terrain has no collider or rises above
    // the camera.
    std::vector<TerrainSampler> terrains;
    world.each<Terrain3D>([&](Entity e, Terrain3D&) {
        TerrainSampler s(cw, e);
        if (s.valid()) terrains.push_back(std::move(s));
    });
    const auto is_static = [&](Entity e) { return is_static_surface(cw, e); };
    // The height of the first static collider along the ray, looking through what moves; NaN when there is none.
    const auto first_static = [&](Vec3 origin, Vec3 dir, float length) {
        if (auto hit = physics.raycast3d(world, origin, dir, length, ro)) {
            if (is_static(hit->entity)) return hit->point.y;
            // Something that moves is in the way: look through it, to the first static collider beyond.
            for (const RaycastHit& h : physics.raycast3d_all(world, origin, dir, length, ro))
                if (is_static(h.entity)) return h.point.y;
        }
        return none;
    };
    for (int i = 0; i < kPrecipRaysPerStep; ++i) {
        int ix = 0, iz = 0;
        const Vec3 origin = cover.next_origin(ix, iz);
        const float roof = first_static(origin, Vec3{0, 1, 0}, kPrecipHeight);
        float ground = first_static(origin, Vec3{0, -1, 0}, kPrecipGroundDepth);
        for (const TerrainSampler& t : terrains) {
            TerrainSample ts;
            // A terrain below the ray's reach does not matter to a drop (it lives for seconds); one in reach, or above,
            // does.
            if (t.sample(origin.x, origin.z, ts) && ts.height > origin.y - kPrecipGroundDepth &&
                (std::isnan(ground) || ts.height > ground))
                ground = ts.height;
        }
        cover.record(ix, iz, roof, ground);
    }
}

}  // namespace fa
