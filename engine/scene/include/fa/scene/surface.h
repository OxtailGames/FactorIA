// Ground surfaces: what a wheel rolls on (asphalt, gravel, snow...). A surface has a grip, a rolling resistance, how loose
// it is, the dust and the mark it leaves and the family of its tyre sound. `Collider3D.surface` and the `surface` key of a
// Terrain layer name one; the project's "surfaces" section of factoria.json changes the built-ins and adds new ones; the
// Weather wets or covers them in snow. A surface is never derived from a collider's friction. docs/VEHICLES.md, "Surfaces".
//
// Data and pure functions only: nothing here touches a World.
#pragma once

#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components_world.h"  // WorldProblem

namespace fa {

// The surface an empty name (or a name nothing knows) stands for.
inline constexpr const char* kDefaultSurface = "asphalt";
inline constexpr int kMaxSurfaces = 256;  // entries of the project's "surfaces" section

struct Surface {
    std::string name;
    float grip = 1.0f;                 // times the friction of the tyre
    float rollingResistance = 0.012f;  // force against the roll, as a share of the load
    float loose = 0.0f;                // 0..1: how much the tyre's loose-ground factor counts (vehicle_math.h)
    float dust = 0.0f;                 // 0..1: how much dust or spray a rolling wheel raises
    Color dustColor{0.62f, 0.56f, 0.46f, 1.0f};
    Color markColor{0.04f, 0.04f, 0.04f, 0.8f};  // of a skid mark; alpha = how much it shows
    std::string sound = "tarmac";                // the family of its tyre sound, or a sound file of the project
    std::string wet;                             // the surface this one becomes in the rain; "" = it does not change
};

// The surfaces of a game: the built-ins with the project's on top.
class SurfaceTable {
public:
    // The built-in surfaces only.
    SurfaceTable();

    // nullptr for a name the table does not have ("" included).
    const Surface* find(std::string_view name) const;
    // The surface called `name`, else (and for "") the default one.
    const Surface& get(std::string_view name) const;
    std::vector<std::string> names() const;
    std::span<const Surface> all() const { return list_; }
    // Replaces the surface of the same name, or appends.
    void set(Surface surface);

private:
    std::vector<Surface> list_;
};

// What is wrong in a project's "surfaces" section (an object name -> settings); `pointer` is where the section sits.
std::vector<WorldProblem> surface_table_problems(const Json& surfaces, const std::string& pointer = "/surfaces");

// The built-ins plus the entries of `surfaces`. What surface_table_problems reports is left out: a bad value keeps the one
// the entry started from.
SurfaceTable surface_table(const Json& surfaces);

// The surface a wheel meets on `name` under the weather (WeatherOutput.wetness and .snowCover, both 0..1): first towards
// the surface's wet variant by `wetness`, then towards the "snow" surface by `snowCover`. Snow never adds grip, and rain only
// does to loose ground (`loose` 0.5 or more: wet sand is firmer). The result keeps the name of the surface asked for. Grip is not yet multiplied by any tyre factor.
Surface surface_under_weather(const SurfaceTable& table, std::string_view name, float wetness, float snowCover);

}  // namespace fa
