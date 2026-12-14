// The scene's wind (M109.4): one wind for every system that moves in it. SceneSettings.wind, windGust and windGustFrequency describe it;
// the foliage, the sprite wind sway, the particles, the spring bones and the clouds each read it through the helpers below, scaled by
// a `sceneWind` multiplier of their own. Everything here is a pure function of the settings, a position and the engine clock (World::time):
// no random numbers and no wall clock, so a replay blows the same way on every machine.
#pragma once

#include "fa/core/math.h"

namespace fa {

struct SceneSettings;

// 2D scenes measure the wind in metres per second like 3D ones, and a metre is this many world units there (the same ratio as the default
// gravity2D, -980, to gravity3D, -9.81). The 2D helpers return world units per second.
constexpr float kWind2DUnitsPerMetre = 100.0f;

// How hard the wind pushes what hangs in it (spring bones): acceleration per second of wind, so a wind of 10 m/s pulls a chain with
// 6 m/s^2 (a stiff chain barely moves, a loose one leans). The 2D chains get it times kWind2DUnitsPerMetre.
constexpr float kWindSpringAcceleration = 0.6f;

// The wind of a scene at one instant: the settings, resolved and clamped. A plain value (copy it into a job), `calm()` is true while
// nothing blows, whatever the gusts.
struct WindField {
    Vec3 wind{};                  // metres per second, the world direction times the speed
    float gust = 0.0f;            // 0..1: the speed varies between (1 - gust) and (1 + gust) times `wind`
    float gustFrequency = 0.25f;  // gusts passing a point per second, 0..10
    double time = 0.0;            // the engine clock the gusts are read at

    bool calm() const { return wind.x == 0.0f && wind.y == 0.0f && wind.z == 0.0f; }

    // The wind at `position` (world metres) with the gusts: m/s. Zero when calm. The gusts are a smooth noise that moves along the wind,
    // so a gust crosses a field instead of the whole field breathing at once.
    Vec3 at(Vec3 position) const;
    // The same for a 2D scene: reads x and y of `wind` and of the position (world units, a metre is kWind2DUnitsPerMetre of them), returns
    // world units per second (z = 0).
    Vec3 at_2d(Vec3 position) const;
    // The steady part, no gusts (what the clouds drift by, and what the effects use under reduce motion). m/s.
    Vec3 steady() const { return wind; }
};

// The wind of `settings` at the clock `time`. Non-finite values count as 0; each component of the wind is clamped to +-1000.
WindField scene_wind_field(const SceneSettings& settings, double time);

// The wind vector (metres per second, gusts included) at `position` at `time`. Deterministic; (0, 0, 0) when the scene's wind is zero.
Vec3 scene_wind_at(const SceneSettings& settings, Vec3 position, double time);

// The gust noise alone, -1..1, at `position` and `time` for gusts that travel along `direction` (a unit vector; any when the wind is
// calm). Exposed for the tests.
float wind_gust_noise(Vec3 position, Vec3 direction, double time, float gustFrequency);

}  // namespace fa
