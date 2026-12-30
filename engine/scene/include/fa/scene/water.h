// Water in 3D (M109): the `Water` component (a lake, a river along a Spline, the ocean), the `Buoyancy` component (what floats), the
// deterministic wave model both the CPU and the GPU evaluate, and the world query that answers "where is the water surface here".
//
// This header is the shared part: the water renderer (W1, W2, W4), the buoyancy system (W3) and the river tools (W5) all build on it. It
// has no renderer and no physics in it: everything here is a pure function of the components, a position and the engine clock
// (World::time), so a replay floats the same boat on every machine. docs/OUTDOORS.md, "Water".
//
// ---- The wave model (Gerstner waves) ----------------------------------------------------------------------------------------
// The surface is a sum of up to kWaterMaxWaves waves. A wave has a unit direction d (in the XZ plane), a wavelength L, an amplitude A (the
// crest is A above the still level, the trough A below), a steepness Q (the horizontal displacement is Q * A) and a phase. With k = 2 pi / L
// and the deep-water dispersion c = sqrt(g L / (2 pi)) (so omega = c k = sqrt(g k), g = kWaterGravity) a point that rests at (x0, z0) is at
//
//     theta = k (d . (x0, z0)) - omega t + phase
//     x = x0 + sum Q A d.x cos(theta)      z = z0 + sum Q A d.z cos(theta)      y = level + sum A sin(theta)
//
// Gerstner waves move points sideways, so crests are sharper than troughs. Q is the same for every wave of a set and is chosen so that
// sum Q k A = `choppiness` (<= 1): the surface never folds over itself (a loop appears at 1), and the horizontal map is a contraction.
// water_waves_at_rest() evaluates the formula above for a REST point (what a vertex shader does for a grid vertex); water_sample_waves()
// answers for a WORLD point (x, z) by finding the rest point that lands there with kWaterInversionIterations (4) fixed-point steps
// p0 <- p - D(p0): the error after the 4 steps is at most choppiness^4 of the total displacement (about 6% at 0.5, 41% at 0.8: choppiness
// near 1 is for the picture, not for buoyancy). The jacobian of the horizontal map is 1 on flat water, falls under 1 where the points
// crowd (a crest about to break) and 0 when they meet: the foam term of the shaders. Waves live in WORLD space (not the entity's): two
// lakes side by side have the same waves, and moving the entity moves the still level, not the pattern. They are defined at the ABSOLUTE
// position (World::origin() + the local one): water_sample_at shifts the phases by the origin, so a floating-origin rebase keeps the pattern.
//
// Determinism. Nothing here calls the C library's transcendentals: sin/cos/pow/exp are fa::det::f64 (docs/design/ARCHITECTURE.md,
// "Determinism of the maths"), the phases are summed in double and the random numbers come from fa::Rng seeded by a hash of the
// component's `seed` (never rand(), never a global generator), so the same component and clock give the same bits on every machine.
// Time is wrapped to kWaterTimePeriod (an hour): every omega is rounded to a whole number of turns per period, so the wrap is seamless
// to within a fraction of a millimetre and the float phase of the shaders never loses precision after hours of play.
//
// ---- The GPU contract (pack_water_waves) -------------------------------------------------------------------------------------
// The shaders read the wave set as an array of vec4 (engine/render/shaders/water_waves.glsl evaluates the same sum; a test keeps this
// layout and the constants of that file equal to the ones here). `count` = the number of waves packed (0..kWaterMaxWaves):
//
//     vec4 [0]            (count, flow.x, flow.z, level)           the header (kWaterPackHeaderVec4 = 1 vec4)
//     vec4 [1 + 2 i]      (direction.x, direction.z, wavelength, amplitude)    wave i (kWaterPackWaveVec4 = 2 vec4 per wave)
//     vec4 [2 + 2 i]      (steepness, speed, phase, 0)
//
// `direction` is WaterWave::direction (x, y of the Vec2 are the world x and z), speed is the phase speed c in m/s, omega = speed * k. The
// time the shader is given is water_wrap_time(World::time). At most kWaterPackMaxVec4 (65) vec4, kWaterPackMaxFloats (260) floats.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <span>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/components_world.h"  // WorldProblem
#include "fa/scene/snapshot_access.h"
#include "fa/scene/spline.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"

namespace fa {

// ---- constants (the GLSL include has the same ones) --------------------------------------------------------------------------
inline constexpr int kWaterMaxWaves = 32;            // waves in a set
inline constexpr double kWaterGravity = 9.81;        // m/s^2, the deep-water dispersion
inline constexpr double kWaterTimePeriod = 3600.0;   // seconds: the wave pattern repeats exactly every period
inline constexpr int kWaterInversionIterations = 4;  // fixed-point steps of water_sample_waves
inline constexpr float kWaterFoamJacobian = 0.8f;    // foam starts where the jacobian falls under this, full at 0
inline constexpr float kWaterMaxSteepness = 8.0f;    // the most a wave's steepness Q can be (tiny waves of a set)
inline constexpr int kWaterPackHeaderVec4 = 1;       // pack_water_waves: the header
inline constexpr int kWaterPackWaveVec4 = 2;         // pack_water_waves: vec4 per wave
inline constexpr int kWaterPackMaxVec4 = kWaterPackHeaderVec4 + kWaterPackWaveVec4 * kWaterMaxWaves;
inline constexpr int kWaterPackMaxFloats = 4 * kWaterPackMaxVec4;
inline constexpr int kBuoyancyMaxPoints = 64;  // Buoyancy.points: at most this many

// ---- the components ----------------------------------------------------------------------------------------------------------

enum class WaterShape : std::int32_t { Plane, Mesh, Spline, Ocean };

// A body of water. The entity's Transform places the still level (its y, and for a plane its centre and yaw). See the doc strings in
// water.cpp (they are the documentation AIs read) and docs/OUTDOORS.md, "Water".
struct Water {
    // Shape
    WaterShape shape = WaterShape::Plane;
    Vec2 size{
        100.0f,
        100.0f};  // plane (and mesh with no known bounds): x and z extent in metres, centred on the entity, times its scale
    std::string mesh;             // shape mesh: a model path
    Entity spline = kNullEntity;  // shape spline: the entity with the Spline
    float widthScale = 1.0f;      // shape spline: times the width of the curve

    // Waves (lakes and rivers)
    float waveHeight = 0.4f;     // m, crest to trough of the main wave
    float waveLength = 12.0f;    // m, of the main wave
    float waveDirection = 0.0f;  // degrees, from +X towards +Z
    float choppiness = 0.5f;     // 0..1, the sum of Q k A of the set
    std::int32_t waveCount = 4;  // 1..8
    std::int32_t seed = 1;
    float flowSpeed = 0.0f;  // m/s: a river's current along the curve (a lake or the plane: along waveDirection)

    // Ocean (shape ocean)
    float windSpeed = 10.0f;           // m/s; negative = the scene wind (and Weather) times sceneWind
    float windDirection = 0.0f;        // degrees from +X towards +Z; negative = the direction of the scene wind
    float fetch = 100.0f;              // km of open water the wind blows over
    float swellHeight = 0.0f;          // m, crest to trough
    float swellDirection = 0.0f;       // degrees
    float swellLength = 150.0f;        // m
    float whitecaps = 0.5f;            // 0..1
    std::int32_t oceanWaveCount = 16;  // 4..32, swell included

    // Look (data for the renderer)
    Color shallowColor{0.10f, 0.55f, 0.55f, 1.0f};
    Color deepColor{0.02f, 0.10f, 0.20f, 1.0f};
    Vec3 absorption{0.40f, 0.08f, 0.04f};  // per metre of water, red green blue
    float clarity = 8.0f;                  // m of visibility
    Color foamColor{1.0f, 1.0f, 1.0f, 1.0f};
    float shoreFoamWidth = 0.6f;  // m
    float foamAmount = 0.5f;      // 0..1
    float refraction = 0.6f;      // 0..1
    float reflection = 1.0f;      // 0..1
    float caustics = 0.5f;        // 0..1
    Color underwaterColor{0.05f, 0.25f, 0.35f, 1.0f};
    float underwaterFogDensity = 0.08f;  // per metre
    bool ripples = true;
    int nearDetail = 0;  // ocean only, 0..2: finer levels of patches near the camera
    bool castShadows = false;
    bool receiveShadows = true;
    float sceneWind = 1.0f;  // 0..4: times the scene wind where windSpeed or windDirection read it
};

// What floats: the buoyancy system (fa/runtime/buoyancy.h, docs/WATER_PHYSICS.md) lifts every dynamic RigidBody3D that has one.
struct Buoyancy {
    Json points = Json::
        array();  // [[x, y, z], ...] local offsets of the sample points; [] = from the Collider3D: the 4 bottom corners of its box (box, capsule, convex, mesh) or the bottom pole (sphere)
    float volume = 0.0f;           // m^3; 0 = from the collider
    float waterDensity = 1000.0f;  // kg/m^3
    float buoyancyScale = 1.0f;
    float linearDrag = 1.0f;
    float angularDrag = 0.5f;
    float flowForce = 1.0f;
    Entity water = kNullEntity;       // the Water that holds it up; none = any Water that covers the point
    Vec3 hullDrag{1.0f, 1.0f, 1.0f};  // times linearDrag along the body's own x (side), y (up) and z (long)
    float planingLift = 0.0f;         // m^2: lift by forward speed at the bow; 0 = none
};

// What is wrong in the data of the components (pointers relative to the component, like spline_problems).
std::vector<WorldProblem> water_problems(const Water& water);
std::vector<WorldProblem> buoyancy_problems(const Buoyancy& buoyancy);

// Registers Water (Feature::Mesh3D) and Buoyancy (Feature::Physics3D) when the profile has them.
void register_water_components(TypeRegistry& registry, FeatureSet fs);

// ---- the wave model ---------------------------------------------------------------------------------------------------------

struct WaterWave {
    Vec2 direction{1.0f, 0.0f};  // unit, in the XZ plane (x = world x, y = world z): the way the crests travel
    float wavelength = 10.0f;    // m
    float amplitude = 0.0f;      // m
    float steepness = 0.0f;      // Q: the horizontal displacement is steepness * amplitude
    float speed = 0.0f;          // m/s, the phase speed c; omega = speed * 2 pi / wavelength
    float phase = 0.0f;          // radians
};

struct WaterWaveSet {
    std::array<WaterWave, kWaterMaxWaves> waves{};
    int count = 0;  // the waves in use, 0..kWaterMaxWaves
    Vec2 flow{};    // m/s, the current (x, z)
    float level =
        0.0f;  // metres: the still height added to the waves (water_wave_set leaves it 0; water_sample_at sets it)
};

// The waves of `water`. A lake or a river: `waveCount` waves around `waveDirection`, each a fixed function of (seed, index) (the first
// waves keep their direction, length, height and phase when waveCount grows; the steepness, shared by the set, follows the sum). The ocean: `oceanWaveCount` waves (the swell first, then waves with wavelengths
// from 1 m to 1 km) whose amplitudes follow a JONSWAP spectrum (Pierson-Moskowitz when the fetch is long enough for a fully developed
// sea) of the wind and fetch; the wavelengths and phases do not depend on the wind, so a wind that changes (Weather) changes the
// heights smoothly. A negative windSpeed / windDirection reads `wind` (its steady part, no gusts, horizontal) times Water.sceneWind.
// Bad numbers are clamped; never fails. `level` is 0.
WaterWaveSet water_wave_set(const Water& water, const WindField& wind);

// The share (0..1) of an ocean's surface that carries whitecaps: Water.whitecaps times what the wind asks of it. None below 3 m/s (a calm sea
// has no foam), growing with the wind to its most at 22 m/s and over (a storm), where `whitecaps` 1 breaks 60% of the surface. The wind is
// the one water_wave_set reads (windSpeed, or the scene wind times sceneWind when it is negative). The renderer places the foam of the
// ocean's waves so that this share of the surface is foam (shaders/water3d.glsl). Deterministic; 0 for a Water that is not an ocean.
float water_whitecap_coverage(const Water& water, const WindField& wind);

// The JONSWAP spectrum behind an ocean's waves (water_wave_set's bands are a = sqrt(2 S(omega) d_omega) of it), for a consumer that adds the
// waves the Gerstner sum leaves out (the renderer's FFT detail, docs/rendering/RENDERING_3D_WATER.md): the same wind, fetch and formula, so
// it never disagrees with water.sample about how rough the sea is. Not an ocean: all zero.
struct WaterSpectrum {
    double alpha = 0.0, peak = 1.0,
           gamma = 1.0;          // the Phillips constant, the peak omega (rad/s) and the peak enhancement
    double windSpeed = 0.0;      // m/s, resolved (the scene wind when the Water's own is negative)
    double windDirection = 0.0;  // degrees in the XZ plane (x = cos, z = sin), the direction the wind blows toward
    bool ocean = false;
};
WaterSpectrum water_spectrum(const Water& water, const WindField& wind);
// S(omega) in m^2 s / rad of `spectrum` at `omega` (rad/s, > 0).
double water_spectrum_density(const WaterSpectrum& spectrum, double omega);

struct WaterSample {
    float height = 0.0f;    // metres: set.level + the waves (world y of the surface for water_sample_at)
    Vec3 normal{0, 1, 0};   // unit
    Vec2 displacement{};    // horizontal displacement (x, z) of the surface point, metres
    float jacobian = 1.0f;  // of the horizontal map: 1 flat, below 1 where points crowd, 0 at a breaking crest
    float foam = 0.0f;      // 0..1 from the jacobian: saturate((kWaterFoamJacobian - jacobian) / kWaterFoamJacobian)
    Vec2 flow{};            // m/s, the current (x, z)
    float level = 0.0f;     // the still level of the water here (world y)
    Entity water = kNullEntity;  // water_sample_at: the entity of the Water
};

// `time` wrapped to [0, kWaterTimePeriod) (a non-finite time is 0): what the shaders are given.
double water_wrap_time(double time);

// The surface above the REST point (x0, z0): height, normal, displacement, jacobian, foam, flow and level of `set` at `time`.
WaterSample water_waves_at_rest(const WaterWaveSet& set, float x0, float z0, double time);
// The surface at the WORLD point (x, z): kWaterInversionIterations fixed-point steps find the rest point that the waves carry to (x, z), then
// water_waves_at_rest() answers for it. The same bits on every machine.
WaterSample water_sample_waves(const WaterWaveSet& set, float x, float z, double time);

// The same waves seen from a point (x, z) metres away: evaluating the result at a rest point p gives what `set` gives at p + (x, z). Only
// the phases change (k d . (x, z) added in double and reduced to one turn), so a renderer can evaluate the waves at positions relative
// to an anchor, and water_sample_at can put the waves in ABSOLUTE coordinates (World::origin() + the local position): a floating-origin
// rebase does not move the pattern. (0, 0) and non-finite numbers return `set` unchanged.
WaterWaveSet water_waves_shifted(const WaterWaveSet& set, double x, double z);

// Writes the GPU layout documented at the top of this file; returns the floats written (4 + 8 * waves). Only the whole waves that fit in
// `maxFloats` are written (the header says how many); 0 when not even the header fits.
std::size_t pack_water_waves(const WaterWaveSet& set, float* out, std::size_t maxFloats);

// ---- the world query ---------------------------------------------------------------------------------------------------------

// What water_sample_at keeps between calls so that it does not rebuild what is expensive: the curves of the splines (keyed by entity and
// World::entity_revision) and the wave sets of the Water components (keyed by a fingerprint of the values they are made from). It belongs to ONE World
// (a call with another World empties it) and to one thread. A caller that asks many times a step (the buoyancy system) keeps one; the
// others pass nothing and a thread_local one is used.
class WaterCache {
public:
    // The local bounds {min, max} of a model, for a Water of shape `mesh`; false when unknown. The scene module cannot read files, so a
    // host that can (the renderer) sets it; without it a mesh is covered like a plane of `size`.
    std::function<bool(const std::string& path, Vec3& min, Vec3& max)> meshBounds;

    // Drops everything.
    void clear();
    // For the tests: how many spline curves and wave sets were built (not found in the cache) so far.
    std::size_t curve_builds() const { return curveBuilds_; }
    std::size_t set_builds() const { return setBuilds_; }

private:
    friend struct WaterCacheAccess;
    struct CurveEntry {
        std::uint64_t revision = 0;
        std::uint64_t used = 0;
        std::shared_ptr<const SplineCurve> curve;
    };
    struct SetEntry {
        std::uint64_t revision = 0;
        std::uint64_t windKey = 0;
        WaterWaveSet set;
    };
    std::weak_ptr<const void> world_;
    std::map<std::uint64_t, CurveEntry> curves_;
    std::map<std::uint64_t, SetEntry> sets_;
    std::uint64_t tick_ = 0;
    std::size_t curveBuilds_ = 0;
    std::size_t setBuilds_ = 0;
};

// The water surface above or below `worldPos`, or nothing when no active Water covers it. A Water covers a point when the point is
//   plane   inside its rect (size, in the entity's frame: its yaw and scale count, its pitch and roll do not: the level is the entity's world y);
//   mesh    inside the world bounds of the model as a plane at the entity's height (WaterCache::meshBounds), else like a plane of `size`;
//   spline  within half the width of the curve (width * widthScale, measured across the curve in the horizontal plane) of the Spline of the
//           entity `spline`; the level is the curve's world height there and the flow is its horizontal tangent times flowSpeed;
//   ocean   everywhere (its level is the entity's world y).
// The result is the waves of that Water on top of its level (flow: waveDirection * flowSpeed for the others), `water` is the entity. When
// several Water cover the point: of the surfaces at or above the point the LOWEST wins (the point is under it: the water it is in), else the
// HIGHEST of those below it (the point is in the air over it). Inactive entities and entities being destroyed are ignored. Reads the World
// only; no renderer. `cache` null = a thread_local one.
std::optional<WaterSample> water_sample_at(const World& world, Vec3 worldPos, WaterCache* cache = nullptr);

// water_sample_at for many points: out[i] is what water_sample_at gives for points[i] (the same bits; empty for a non-finite point),
// for the first min(points.size(), out.size()) points, the others of `out` are emptied. The list of the waters, the clock, the wind and the
// shifted wave set of each Water are made once for the call, not once per point: a caller that asks about many points of one frame
// (the buoyancy points of a body) should use this.
void water_sample_many(const World& world, std::span<const Vec3> points, std::span<std::optional<WaterSample>> out,
                       WaterCache* cache = nullptr);

// ---- ripple requests (water.ripple) -----------------------------------------------------------------------------------------
// A script's request for a ripple on a Water (a stone that lands, a drop, a fish, an oar): VISUAL ONLY, like the ripples bodies leave
// (docs/rendering/RENDERING_3D_WATER.md, "Ripples"). The command `water.ripple` pushes it here (the World keeps one queue); the water
// renderer takes the queue empty each frame, at the point where it makes the splashes of the bodies, and pushes the field of the ripples. Nothing
// reads the queue when nothing is drawn (a headless run, the low graphics preset, a GPU that cannot sample RGBA32F): push() drops the
// requests older than kWaterRippleMaxAge seconds of the engine clock before it counts the waiting ones, so with no renderer at all the queue
// holds at most the requests of the last kWaterRippleMaxAge seconds (more than kWaterRippleQueueMax of them are refused).
inline constexpr int kWaterRippleQueueMax = 64;  // requests waiting at once; more are refused (counted by dropped())
inline constexpr float kWaterRippleMinRadius = 0.1f;  // metres: the range of WaterRippleRequest::radius
inline constexpr float kWaterRippleMaxRadius = 6.0f;
inline constexpr double kWaterRippleMaxAge =
    0.5;  // seconds of World::time a request waits for a renderer before it is dropped

struct WaterRippleRequest {
    double
        x = 0.0,
        z = 0.0;  // ABSOLUTE metres (World::origin() + the local position): the pattern does not move when the origin is rebased
    float radius = 0.5f;  // metres, kWaterRippleMinRadius..kWaterRippleMaxRadius
    float strength =
        0.3f;  // 0..1; 1 is the strongest push a ripple has (a body falling in at about 25 m/s), 0.2 a stone dropped from a few metres
    Entity water =
        kNullEntity;  // the Water it was asked for (the renderer ignores it when that Water is gone or has `ripples` off)
    double time = 0.0;  // World::time when it was asked
};

class WaterRippleQueue {
public:
    // Drops the requests asked before request.time - kWaterRippleMaxAge, then appends it; false (and counted in dropped()) when
    // kWaterRippleQueueMax younger ones are still waiting.
    bool push(const WaterRippleRequest& request);
    // Moves the waiting requests out (oldest first) and leaves the queue empty.
    std::vector<WaterRippleRequest> take();
    // Drops the requests asked before World::time `time` (a renderer that draws no ripples calls it each frame, so the queue never fills up).
    void discard_before(double time);
    void clear();
    std::size_t size() const;
    std::uint64_t dropped() const;  // refused since the World was made

private:
    template <class>
    friend struct snap::Access;
    mutable std::mutex mutex_;
    std::vector<WaterRippleRequest> requests_;
    std::uint64_t dropped_ = 0;
};
WaterRippleQueue& water_ripple_queue(World& world);
const WaterRippleQueue& water_ripple_queue(const World& world);

}  // namespace fa
