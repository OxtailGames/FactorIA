// What the ground is under a wheel: the collider the solver found, its surface and the weather.
#include <algorithm>
#include <string>

#include "fa/runtime/vehicle.h"
#include "fa/scene/components.h"
#include "fa/scene/terrain.h"
#include "fa/scene/weather.h"

namespace fa {

GroundSample vehicle_ground_at(const World& world, const SurfaceTable& surfaces, Entity ground, Vec3 point) {
    const WeatherOutput& weather = weather_output(world);
    const auto under_weather = [&](const std::string& name) {
        const Surface s = surface_under_weather(surfaces, name.empty() ? std::string(kDefaultSurface) : name,
                                                weather.wetness, weather.snowCover);
        return GroundSample{s.name, s.grip, s.rollingResistance, s.loose};
    };
    if (ground.is_null() || !world.alive(ground)) return under_weather({});

    // A terrain: its painted layers, each with its surface, in the proportion they are painted here.
    if (const Terrain3D* terrain = world.get<Terrain3D>(ground); terrain && terrain->layers.is_array()) {
        TerrainLayerWeights weights;
        if (!terrain->layers.empty() && terrain_layer_weights(world, ground, point.x, point.z, weights)) {
            GroundSample mix{{}, 0.0f, 0.0f, 0.0f};
            float most = 0.0f;
            const int count = std::min<int>(weights.count, static_cast<int>(terrain->layers.size()));
            for (int i = 0; i < count; ++i) {
                const float w = weights.weight[i];
                if (!(w > 0.0f)) continue;
                const Json& layer = terrain->layers[static_cast<std::size_t>(i)];
                std::string name;
                if (layer.is_object()) {
                    const auto it = layer.find("surface");
                    if (it != layer.end() && it->is_string()) name = it->get<std::string>();
                }
                const GroundSample s = under_weather(name);
                mix.grip += w * s.grip;
                mix.rolling += w * s.rolling;
                mix.loose += w * s.loose;
                if (w > most) {
                    most = w;
                    mix.name = s.name;
                }
            }
            if (most > 0.0f) return mix;
        }
    }
    const Collider3D* collider = world.get<Collider3D>(ground);
    return under_weather(collider ? collider->surface : std::string());
}

}  // namespace fa
