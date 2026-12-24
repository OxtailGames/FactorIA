// Precipitation (M109 P6, docs/outdoors/OUTDOORS_WEATHER.md, "Precipitation"): the rain, snow and dust a Weather lets fall, drawn with the ordinary
// particle system, and the COVER MAP that keeps them off what is under a roof.
//
// ---- The emitter ----
// update_precipitation() runs once per fixed step, right after update_weather(). While weather_output() says something falls it makes
// ONE ParticleEmitter entity (named "Precipitation", EntityInfo::streamedProxy: never saved, never listed, rebuilt from the Weather
// after a load), moves it with the active camera and sets its rate to the look's rate times `precipitation`. The particles live in
// world space, so a moving camera does not drag the falling drops; the global wind pushes them (the emitter's `sceneWind`, through
// drag). The look of each kind is built in (rain, snow and dust) or a prefab named by Weather.precipitationLooks. With a perspective
// camera the drops are born in a box above the camera (3D); with an orthographic one in a strip above the view (2D). A Weather with
// precipitationParticles off, or with nothing falling, makes no emitter; an emitter that exists stops emitting and ends itself
// (autoDestroy) when its last drop is gone.
//
// ---- The cover map ----
// A grid of kPrecipGridSide x kPrecipGridSide cells of kPrecipCellSize metres around the 3D camera. A cell is COVERED when a ray cast
// straight up from the camera's height at the cell's centre hits a static collider within kPrecipHeight metres; the cell then keeps
// the height of the hit (the roof). A second ray cast straight DOWN from the same point, kPrecipGroundDepth metres long, finds the GROUND
// of the cell: the first static collider under the camera's height (a floor, a car's roof), or the Terrain3D height there when it is
// higher; a drop that reaches the ground dies on it. The runtime (fa/runtime/weather_cover.h) measures kPrecipRaysPerStep cells a step
// (an up ray and a down ray each, so twice that many raycasts), walking the whole grid in order, so a full refresh takes
// kPrecipGridSide^2 / kPrecipRaysPerStep steps (16) and what moved is seen again within that.
// The grid is anchored to the world (a cell is an absolute integer position), so moving the camera only shows the cells that
// enter the window as unknown until their ray is cast. Nothing here reads a clock or a random number: the same scene and steps give
// the same map. The map is empty (every query unknown) in a 2D scene: see docs/OUTDOORS.md for why.
#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/snapshot_access.h"

namespace fa {

class World;

inline constexpr int kPrecipGridSide = 32;      // cells along x and z
inline constexpr float kPrecipCellSize = 1.0f;  // metres
inline constexpr float kPrecipHeight =
    12.0f;  // metres above the camera: the length of a cover ray and where 3D drops are born
inline constexpr float kPrecipGroundDepth = 40.0f;  // metres below the camera: the length of a ground ray
inline constexpr int kPrecipRaysPerStep =
    64;  // cells measured in one fixed step, each with one ray up and one down (128 raycasts)
inline constexpr int kPrecipMaxParticles =
    4000;  // live drops of the emitter, whatever the look says (the engine's own cap is 10000)

// What the cover map knows about one point.
enum class CoverState : std::uint8_t { Unknown, Open, Covered };

class PrecipitationCover {
public:
    // True while the map is kept up to date (a 3D camera and something that wants it). Every query is Unknown otherwise.
    bool active() const { return active_; }

    // The scene side: moves the window to `camera` (metres, world) and keeps the map while `rebaseCount` (World::rebase_count()) is the
    // same: a floating-origin rebase empties it. Call deactivate() when the map is not wanted.
    void begin(Vec3 camera, std::uint64_t rebaseCount);
    void deactivate();

    // The cast side (the runtime): the next cell to measure. Returns its centre at the camera's height, and the cell for record().
    // Call kPrecipRaysPerStep times a step while active(). The ground ray starts at the same point and points down.
    Vec3 next_origin(int& ix, int& iz);
    // The result of the ray of cell (ix, iz): `roofY` is the height of the first static collider above it, or NaN when there was none.
    // This form records no ground for the cell (see the next one).
    void record(int ix, int iz, float roofY);

    // The state of the cell that holds `p` (Unknown outside the window, for a cell not measured yet and while not active()). Open and
    // Covered are about the cell; `covered_at` also tests the height.
    CoverState state_at(Vec3 p, float* roofY = nullptr) const;
    // True when `p` is in a covered cell and below its roof. False for unknown cells.
    bool covered_at(Vec3 p) const;

    // The renderer's copy of the map (the weather look stays off under a roof): out[slot] is the roof's height of the cell that lives in ring slot
    // `slot` ((ix mod 32) * 32 + (iz mod 32), what the shader computes from a world position) when that cell is Covered and inside the window,
    // else -1e30 (open, unknown or not in the window: no point is below it). `ox` and `oz` are the lowest cell of the window. Returns false, and leaves the outputs alone,
    // while not active().
    bool export_window(float out[kPrecipGridSide * kPrecipGridSide], int& ox, int& oz) const;

    // Tests: how many cells hold a measurement of the window now.
    int known_cells() const;
    // The World::rebase_count() the map was last moved at (begin()): a map whose count differs from the world's holds cells of the old origin.
    std::uint64_t rebase_count() const { return rebase_; }

    // ---- the ground (M109 P9c) ----
    // Like record(ix, iz, roofY), and `groundY` is the height of the ground of the cell (the first static collider the down ray hit, or
    // the terrain under it), or NaN when there is none within kPrecipGroundDepth (a drop then falls on).
    void record(int ix, int iz, float roofY, float groundY);
    // The ground of the cell that holds `p`: false for an unknown cell and for one with no ground (the height goes to *groundY).
    bool ground_at(Vec3 p, float* groundY = nullptr) const;
    // True when `p` is in a cell with a known ground and at or below it.
    bool below_ground_at(Vec3 p) const;
    // What stops a drop at `p`: true when it is under the roof of its cell (`surfaceY` = the roof) or at or below the ground (the
    // ground). The roof wins where both hold.
    bool stops_at(Vec3 p, float* surfaceY = nullptr) const;

    struct Cell {
        std::int32_t ix = 0, iz = 0;
        float roof = 0.0f;
        float ground = 0.0f;  // NaN: none
        CoverState state = CoverState::Unknown;
    };

private:
    template <class>
    friend struct snap::Access;
    static int slot_of(int ix, int iz);
    const Cell* known_cell(Vec3 p) const;  // the measured cell that holds p, or null
    bool in_window(int ix, int iz) const {
        return ix >= ox_ && ix < ox_ + kPrecipGridSide && iz >= oz_ && iz < oz_ + kPrecipGridSide;
    }

    std::array<Cell, std::size_t(kPrecipGridSide) * std::size_t(kPrecipGridSide)> cells_{};
    bool active_ = false;
    std::int32_t ox_ = 0, oz_ = 0;  // the lowest cell of the window
    float refY_ = 0.0f;             // the camera's height: where the rays start
    std::uint32_t cursor_ = 0;      // the next cell of the window to measure
    std::uint64_t rebase_ = 0;
};

// What the driver keeps for the world (WeatherStore::precip): the map, the emitter and the look it was built for.
struct PrecipitationState {
    PrecipitationCover cover;
    Entity emitter = kNullEntity;
    // What the emitter was built for. A change of kind, of 2D or 3D or of the prefab look starts a NEW emitter (the old one stops and
    // its live drops fall out with the look they were born with); a change of the size of the view (a zoom) rebuilds it in place.
    struct Built {
        bool valid = false;
        int kind = -1;
        bool is3D = true;
        std::int64_t height =
            0;  // the height of the view, in quarter octaves (log2 * 4): a zoom rebuilds in steps of about 19%
        std::string prefab;
    } built;
    std::vector<std::string> warnedLooks;  // the Weather.precipitationLooks entries already warned about (once each)
    float fullRate = 0.0f;                 // particles per second at precipitation 1
    // The prefab looks read so far, by kind (0 none/rain, 1 snow, 2 dust): the path they were read from and what was read.
    struct Look {
        std::string path;
        bool tried = false, ok = false;
        ParticleEmitter emitter;
    };
    Look looks[3];
};

// Drives the precipitation emitter and the cover map from weather_output(), see the top of this file. `design` is the size of the game
// target in pixels (a 2D camera with orthoSize 0 shows its height). Call once per fixed step after update_weather(); it costs one
// branch while no Weather drives the world.
void update_precipitation(World& world, Vec2 design);

}  // namespace fa
