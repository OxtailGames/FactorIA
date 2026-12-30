// Water in 3D (M109): the components, the Gerstner wave model and the world query (fa/scene/water.h). No std::sin/cos/exp/pow here (the
// determinism scan, engine/core/tests/test_det_scan.cpp): every transcendental is fa::det::f64, and the angles are summed in double.
#include "fa/scene/water.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

constexpr double kWPi = 3.14159265358979323846;
constexpr double kWTwoPi = 2.0 * kWPi;
constexpr double kWDegToRad = kWPi / 180.0;
constexpr double kWRadToDeg = 180.0 / kWPi;
constexpr double kMaxSlope = 0.8;  // k * A of one wave never goes past this (a Gerstner wave breaks at 1)
constexpr float kMaxSize = 100000.0f;
constexpr double kOceanMinLength = 1.0;           // m: the shortest wave of the spectrum
constexpr double kOceanMaxLength = 1000.0;        // m: the longest
constexpr double kMaxSpreadDeg = 55.0;            // lakes and rivers: how far the other waves turn from waveDirection
constexpr double kOceanSpreadDeg = 85.0;          // the ocean: the waves turn up to this far from the wind
constexpr double kWhitecapCalmSpeed = 3.0;        // m/s: under it the sea has no whitecaps
constexpr double kWhitecapStormSpeed = 22.0;      // m/s: from it the wind asks no more of them
constexpr double kWhitecapMaxCoverage = 0.6;      // the share of the surface at whitecaps 1 in a storm
constexpr double kFullyDevelopedFetch = 22000.0;  // g F / U^2 above which the sea is fully developed
constexpr std::size_t kMaxCachedCurves = 16;
constexpr std::size_t kMaxCachedSets = 256;

bool finite2(float a, float b) { return std::isfinite(a) && std::isfinite(b); }

double clampd(double v, double lo, double hi) { return v < lo ? lo : (v > hi ? hi : v); }
double finite_or(double v, double fallback) { return std::isfinite(v) ? v : fallback; }

// The generator of a component: PCG32 of the engine seeded by a splitmix64 hash of (seed, salt), so near seeds do not give near numbers
// and a salt gives each use of one seed its own stream.
Rng seeded_rng(std::int32_t seed, std::uint64_t salt) {
    std::uint64_t z = std::uint64_t(std::uint32_t(seed)) * 0x9E3779B97F4A7C15ULL + salt * 0xD1B54A32D192ED03ULL;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    z ^= z >> 31;
    return Rng(z);
}

// One wave from its direction (degrees), wavelength, amplitude and phase: the amplitude is limited to k A <= kMaxSlope, and the speed is the
// deep-water one with omega rounded to a whole number of turns per kWaterTimePeriod (so the wrapped time is seamless). Steepness is set later.
WaterWave make_wave(double dirDeg, double length, double amplitude, double phase) {
    length = clampd(finite_or(length, 10.0), 0.05, 5000.0);
    const double k = kWTwoPi / length;
    amplitude = clampd(finite_or(amplitude, 0.0), 0.0, kMaxSlope / k);
    const double omega0 = det::f64::sqrt(kWaterGravity * k);
    const double turns = std::max(1.0, std::floor(omega0 * kWaterTimePeriod / kWTwoPi + 0.5));
    const double omega = turns * kWTwoPi / kWaterTimePeriod;
    double s, c;
    det::f64::sin_cos(dirDeg * kWDegToRad, s, c);
    WaterWave w;
    w.direction = {float(c), float(s)};
    w.wavelength = float(length);
    w.amplitude = float(amplitude);
    w.speed = float(omega / k);
    w.phase = float(phase);
    return w;
}

// The wind a Water reads: speed in m/s and direction in degrees, from the component or (negative) from the scene wind.
void resolve_wind(const Water& water, const WindField& wind, double& speed, double& dirDeg) {
    const Vec3 w = wind.steady();
    const double wx = finite_or(w.x, 0.0), wz = finite_or(w.z, 0.0);
    const double scale = clampd(finite_or(water.sceneWind, 1.0), 0.0, 4.0);
    speed = finite_or(water.windSpeed, -1.0);
    if (speed < 0.0) speed = det::f64::sqrt(wx * wx + wz * wz) * scale;
    speed = clampd(speed, 0.0, 200.0);
    dirDeg = finite_or(water.windDirection, -1.0);
    if (dirDeg < 0.0) dirDeg = (wx == 0.0 && wz == 0.0) ? 0.0 : det::f64::atan2(wz, wx) * kWRadToDeg;
}

// The JONSWAP spectrum S(omega) in m^2 s / rad for wind U (m/s) and fetch F (m). The fetch is limited to the fully developed one
// (g F / U^2 = 22000), where alpha is the Pierson-Moskowitz 0.0081 and the peak enhancement has gone: a long fetch is the PM sea.
struct Spectrum {
    double alpha = 0.0081, peak = 1.0, gamma = 1.0;
    Spectrum(double u, double fetchM) {
        u = std::max(u, 0.05);
        const double x = std::min(kWaterGravity * fetchM / (u * u), kFullyDevelopedFetch);
        alpha = 0.076 * det::f64::pow(x, -0.22);
        peak = 22.0 * (kWaterGravity / u) * det::f64::pow(x, -1.0 / 3.0);
        gamma = 1.0 + 2.3 * (1.0 - x / kFullyDevelopedFetch);
    }
    double at(double w) const { return density(alpha, peak, gamma, w); }
    static double density(double alpha, double peak, double gamma, double w) {
        const double w2 = w * w;
        const double ratio = peak / w;
        const double r2 = ratio * ratio;
        const double base = alpha * kWaterGravity * kWaterGravity / (w2 * w2 * w) * det::f64::exp(-1.25 * r2 * r2);
        const double sigma = w <= peak ? 0.07 : 0.09;
        const double d = (w - peak) / (sigma * peak);
        return base * det::f64::pow(gamma, det::f64::exp(-0.5 * d * d));
    }
};

// Sets Q of every wave so that sum Q k A = choppiness (at most; Q is limited to kWaterMaxSteepness).
void set_steepness(WaterWaveSet& set, double choppiness) {
    double sum = 0.0;
    for (int i = 0; i < set.count; ++i)
        sum += (kWTwoPi / double(set.waves[std::size_t(i)].wavelength)) * set.waves[std::size_t(i)].amplitude;
    const double q = sum > 1e-9 ? std::min(clampd(choppiness, 0.0, 1.0) / sum, double(kWaterMaxSteepness)) : 0.0;
    for (int i = 0; i < set.count; ++i) set.waves[std::size_t(i)].steepness = float(q);
}

void direction_of(double deg, double& x, double& z) { det::f64::sin_cos(deg * kWDegToRad, z, x); }

}  // namespace

WaterWaveSet water_wave_set(const Water& water, const WindField& wind) {
    WaterWaveSet set;
    const double choppiness = clampd(finite_or(water.choppiness, 0.5), 0.0, 1.0);
    if (water.shape != WaterShape::Ocean) {
        const int n = std::clamp(int(water.waveCount), 1, 8);
        const double height = clampd(finite_or(water.waveHeight, 0.4), 0.0, 50.0);
        const double length = clampd(finite_or(water.waveLength, 12.0), 0.1, 2000.0);
        const double base = finite_or(water.waveDirection, 0.0);
        Rng rng = seeded_rng(water.seed, 1);
        double scale = 1.0;  // wavelength of wave i over wave 0
        for (int i = 0; i < n; ++i) {
            // Four numbers a wave, always, so wave i does not depend on how many waves there are.
            const double uDir = double(rng.next_float()), uLen = double(rng.next_float());
            const double uPhase = double(rng.next_float()), uAmp = double(rng.next_float());
            double turn = 0.0, jitterLen = 1.0, jitterAmp = 1.0;
            if (i > 0) {
                turn = (2.0 * uDir - 1.0) * kMaxSpreadDeg;
                jitterLen = 0.85 + 0.3 * uLen;
                jitterAmp = 0.8 + 0.4 * uAmp;
                scale *= 0.72;
            }
            const double l = length * scale * jitterLen;
            set.waves[std::size_t(i)] =
                make_wave(base + turn, l, 0.5 * height * (l / length) * jitterAmp, uPhase * kWTwoPi);
        }
        set.count = n;
        set_steepness(set, choppiness);
        double fx, fz;
        direction_of(base, fx, fz);
        const double flow = clampd(finite_or(water.flowSpeed, 0.0), -50.0, 50.0);
        set.flow = {float(fx * flow), float(fz * flow)};
        return set;
    }

    // The ocean: the swell first, then the spectrum.
    const int total = std::clamp(int(water.oceanWaveCount), 4, kWaterMaxWaves);
    double speed = 0.0, dir = 0.0;
    resolve_wind(water, wind, speed, dir);
    const double swell = clampd(finite_or(water.swellHeight, 0.0), 0.0, 30.0);
    const double swellDir = finite_or(water.swellDirection, 0.0);
    const double swellLen = clampd(finite_or(water.swellLength, 150.0), 5.0, 1000.0);
    Rng swellRng = seeded_rng(water.seed, 2);
    const double swellPhaseA = double(swellRng.next_float()) * kWTwoPi,
                 swellPhaseB = double(swellRng.next_float()) * kWTwoPi;
    int n = 0;
    if (swell > 0.0) {
        set.waves[0] = make_wave(swellDir, swellLen, 0.5 * swell, swellPhaseA);
        set.waves[1] = make_wave(swellDir + 7.0, swellLen * 1.17, 0.5 * swell * 0.45, swellPhaseB);
        n = 2;
    }
    const int bands = total - n;  // at least 2
    const double fetchM = clampd(finite_or(water.fetch, 100.0), 1.0, 10000.0) * 1000.0;
    const Spectrum spectrum(speed, std::max(fetchM, 1000.0));
    const double ratio = det::f64::pow(kOceanMaxLength / kOceanMinLength, 1.0 / double(bands - 1));
    const double lnRatio = det::f64::log(ratio);
    Rng rng = seeded_rng(water.seed, 3);
    double length = kOceanMinLength;
    for (int i = 0; i < bands; ++i, length *= ratio) {
        const double uDir = double(rng.next_float()), uLen = double(rng.next_float()),
                     uPhase = double(rng.next_float());
        // a jitter of up to +-17.5% of the band, capped so a few wide bands (a low oceanWaveCount) never give a length <= 0
        const double l = length * (1.0 + 0.35 * (uLen - 0.5) * std::min(ratio - 1.0, 1.0));
        const double omega = det::f64::sqrt(kWaterGravity * kWTwoPi / l);
        const double turn = (2.0 * uDir - 1.0) * kOceanSpreadDeg;
        const double spread = std::fabs(det::f64::cos(turn * kWDegToRad));
        // a = sqrt(2 S(omega) d_omega), with d_omega = omega ln(ratio) / 2 for bands spaced by `ratio` in wavelength
        const double amplitude = det::f64::sqrt(2.0 * spectrum.at(omega) * 0.5 * omega * lnRatio) * spread;
        set.waves[std::size_t(n++)] = make_wave(dir + turn, l, amplitude, uPhase * kWTwoPi);
    }
    set.count = n;
    set_steepness(set, choppiness);
    return set;
}

WaterSpectrum water_spectrum(const Water& water, const WindField& wind) {
    WaterSpectrum out;
    if (water.shape != WaterShape::Ocean) return out;
    double speed = 0.0, dir = 0.0;
    resolve_wind(water, wind, speed, dir);
    const double fetchM = clampd(finite_or(water.fetch, 100.0), 1.0, 10000.0) * 1000.0;
    const Spectrum spectrum(speed, std::max(fetchM, 1000.0));  // the very construction of water_wave_set
    out.alpha = spectrum.alpha;
    out.peak = spectrum.peak;
    out.gamma = spectrum.gamma;
    out.windSpeed = speed;
    out.windDirection = dir;
    out.ocean = true;
    return out;
}

double water_spectrum_density(const WaterSpectrum& spectrum, double omega) {
    if (!spectrum.ocean || !(omega > 0.0) || !std::isfinite(omega)) return 0.0;
    return Spectrum::density(spectrum.alpha, spectrum.peak, spectrum.gamma, omega);
}

float water_whitecap_coverage(const Water& water, const WindField& wind) {
    if (water.shape != WaterShape::Ocean) return 0.0f;
    double speed = 0.0, dir = 0.0;
    resolve_wind(water, wind, speed, dir);
    const double t = clampd((speed - kWhitecapCalmSpeed) / (kWhitecapStormSpeed - kWhitecapCalmSpeed), 0.0, 1.0);
    const double whitecaps = clampd(finite_or(water.whitecaps, 0.5), 0.0, 1.0);
    return float(kWhitecapMaxCoverage * whitecaps * t * det::f64::sqrt(t));
}

double water_wrap_time(double time) {
    if (!std::isfinite(time)) return 0.0;
    double t = std::fmod(time, kWaterTimePeriod);
    if (t < 0.0) t += kWaterTimePeriod;
    return t >= kWaterTimePeriod ? 0.0 : t;
}

namespace {

struct Eval {
    double sx = 0.0, sz = 0.0, h = 0.0;      // horizontal displacement and height above the level
    double hx = 0.0, hz = 0.0;               // d height / d rest x, z
    double jxx = 0.0, jzz = 0.0, jxz = 0.0;  // sums of Q A k d d sin
};

// The sum over the waves at the REST point (x0, z0) at the wrapped time t. `derivatives` false skips the slopes (the inversion steps).
Eval eval_waves(const WaterWaveSet& set, double x0, double z0, double t, bool derivatives) {
    Eval e;
    const int n = std::clamp(set.count, 0, kWaterMaxWaves);
    for (int i = 0; i < n; ++i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        const double length = std::max(double(w.wavelength), 1e-3);
        const double k = kWTwoPi / length;
        const double dx = double(w.direction.x), dz = double(w.direction.y);
        const double theta = k * (dx * x0 + dz * z0) - double(w.speed) * k * t + double(w.phase);
        double s, c;
        det::f64::sin_cos(theta, s, c);
        const double a = double(w.amplitude), qa = double(w.steepness) * a;
        e.sx += qa * dx * c;
        e.sz += qa * dz * c;
        e.h += a * s;
        if (derivatives) {
            const double ak = a * k, qak = qa * k;
            e.hx += ak * dx * c;
            e.hz += ak * dz * c;
            e.jxx += qak * dx * dx * s;
            e.jzz += qak * dz * dz * s;
            e.jxz += qak * dx * dz * s;
        }
    }
    return e;
}

WaterSample to_sample(const WaterWaveSet& set, const Eval& e) {
    WaterSample s;
    s.level = set.level;
    s.height = float(double(set.level) + e.h);
    s.displacement = {float(e.sx), float(e.sz)};
    // dP/dx0 = (1 - jxx, hx, -jxz), dP/dz0 = (-jxz, hz, 1 - jzz); the normal is dP/dz0 x dP/dx0 (up on flat water).
    const double nx = -e.hz * e.jxz - (1.0 - e.jzz) * e.hx;
    const double ny = (1.0 - e.jzz) * (1.0 - e.jxx) - e.jxz * e.jxz;
    const double nz = -e.jxz * e.hx - e.hz * (1.0 - e.jxx);
    const double len = det::f64::sqrt(nx * nx + ny * ny + nz * nz);
    s.normal = len > 1e-12 ? Vec3{float(nx / len), float(ny / len), float(nz / len)} : Vec3{0.0f, 1.0f, 0.0f};
    s.jacobian = float(ny);
    s.foam = std::clamp((kWaterFoamJacobian - s.jacobian) / kWaterFoamJacobian, 0.0f, 1.0f);
    s.flow = set.flow;
    return s;
}

}  // namespace

WaterSample water_waves_at_rest(const WaterWaveSet& set, float x0, float z0, double time) {
    if (!finite2(x0, z0)) x0 = z0 = 0.0f;
    return to_sample(set, eval_waves(set, double(x0), double(z0), water_wrap_time(time), true));
}

WaterSample water_sample_waves(const WaterWaveSet& set, float x, float z, double time) {
    if (!finite2(x, z)) x = z = 0.0f;
    const double t = water_wrap_time(time);
    const double px = double(x), pz = double(z);
    double rx = px, rz = pz;
    for (int i = 0; i < kWaterInversionIterations; ++i) {
        const Eval e = eval_waves(set, rx, rz, t, false);
        rx = px - e.sx;
        rz = pz - e.sz;
    }
    return to_sample(set, eval_waves(set, rx, rz, t, true));
}

WaterWaveSet water_waves_shifted(const WaterWaveSet& set, double x, double z) {
    if (!std::isfinite(x) || !std::isfinite(z) || (x == 0.0 && z == 0.0)) return set;
    WaterWaveSet out = set;
    const int n = std::clamp(set.count, 0, kWaterMaxWaves);
    for (int i = 0; i < n; ++i) {
        WaterWave& w = out.waves[std::size_t(i)];
        if (!(w.wavelength > 0.0f)) continue;
        const double k = kWTwoPi / std::max(double(w.wavelength), 1e-3);
        const double phase =
            std::fmod(double(w.phase) + k * (double(w.direction.x) * x + double(w.direction.y) * z), kWTwoPi);
        w.phase = float(phase);
    }
    return out;
}

std::size_t pack_water_waves(const WaterWaveSet& set, float* out, std::size_t maxFloats) {
    if (!out || maxFloats < 4) return 0;
    const std::size_t perWave = 4 * std::size_t(kWaterPackWaveVec4);
    const std::size_t fit = (maxFloats - 4 * std::size_t(kWaterPackHeaderVec4)) / perWave;
    const std::size_t n = std::min<std::size_t>(std::size_t(std::clamp(set.count, 0, kWaterMaxWaves)), fit);
    out[0] = float(n);
    out[1] = set.flow.x;
    out[2] = set.flow.y;
    out[3] = set.level;
    float* p = out + 4 * std::size_t(kWaterPackHeaderVec4);
    for (std::size_t i = 0; i < n; ++i, p += perWave) {
        const WaterWave& w = set.waves[i];
        p[0] = w.direction.x;
        p[1] = w.direction.y;
        p[2] = w.wavelength;
        p[3] = w.amplitude;
        p[4] = w.steepness;
        p[5] = w.speed;
        p[6] = w.phase;
        p[7] = 0.0f;
    }
    return 4 * std::size_t(kWaterPackHeaderVec4) + n * perWave;
}

// ---- validation --------------------------------------------------------------------------------------------------------------

std::vector<WorldProblem> water_problems(const Water& w) {
    std::vector<WorldProblem> out;
    auto problem = [&](bool error, const char* pointer, std::string message, std::string hint) {
        out.push_back({error, pointer, std::move(message), std::move(hint)});
    };
    const bool sized = w.shape == WaterShape::Plane || w.shape == WaterShape::Mesh;
    if (sized && !(w.size.x > 0.0f && w.size.x <= kMaxSize && w.size.y > 0.0f && w.size.y <= kMaxSize))
        problem(true, "/size",
                std::format("Water.size is [{:g}, {:g}], but both sides must be above 0 and at most {:g} metres",
                            w.size.x, w.size.y, kMaxSize),
                "Write the extent of the lake in metres, for example \"size\": [100, 100].");
    if (w.shape == WaterShape::Mesh && w.mesh.empty())
        problem(false, "/mesh",
                "Water.shape is \"mesh\" but `mesh` is empty, so the water covers a plane of `size` instead",
                "Set `mesh` to a model path, or use \"shape\": \"plane\".");
    if (w.shape != WaterShape::Ocean && w.waveLength > 0.0f && std::isfinite(w.waveLength) &&
        std::isfinite(w.waveHeight) && kWPi * double(w.waveHeight) / double(w.waveLength) > kMaxSlope)
        problem(false, "/waveHeight",
                std::format(
                    "Water.waveHeight {:g} m over waveLength {:g} m is steeper than a wave can be; the wave is cut to "
                    "a height of {:.3g} m",
                    w.waveHeight, w.waveLength, kMaxSlope * double(w.waveLength) / kWPi),
                "Lower waveHeight or raise waveLength (a wave breaks when its height is above 0.25 of its length).");
    return out;
}

std::vector<WorldProblem> buoyancy_problems(const Buoyancy& b) {
    std::vector<WorldProblem> out;
    auto problem = [&](std::string pointer, std::string message, std::string hint) {
        out.push_back({true, std::move(pointer), std::move(message), std::move(hint)});
    };
    if (!b.points.is_array()) {
        problem("/points", "Buoyancy.points must be an array of [x, y, z] offsets",
                "Example: [[-1, 0, -2], [1, 0, -2], [-1, 0, 2], [1, 0, 2]], or [] for the corners of the collider.");
        return out;
    }
    if (b.points.size() > std::size_t(kBuoyancyMaxPoints))
        problem("/points",
                std::format("Buoyancy.points has {} points, but the most is {}", b.points.size(), kBuoyancyMaxPoints),
                "Use fewer points (4 to 8 are enough for a boat), or split the body.");
    for (std::size_t i = 0; i < b.points.size() && i < std::size_t(kBuoyancyMaxPoints) + 8; ++i) {
        const Json& p = b.points[i];
        const std::string at = "/points/" + std::to_string(i);
        bool ok = p.is_array() && p.size() == 3;
        for (std::size_t j = 0; ok && j < 3; ++j)
            ok = p[j].is_number() && std::isfinite(p[j].get<double>()) && std::fabs(p[j].get<double>()) <= 10000.0;
        if (!ok)
            problem(
                at,
                std::format("Buoyancy.points[{}] must be [x, y, z], three finite numbers of at most 10000 metres", i),
                "Each point is a local offset from the entity, for example [0.5, -0.2, 1].");
    }
    return out;
}

// ---- reflection --------------------------------------------------------------------------------------------------------------

void register_water_components(TypeRegistry& r, FeatureSet fs) {
    if (feature_on(fs, Feature::Mesh3D))
        r.add<Water>(
             "Water",
             "A body of water in 3D: a lake or pond (`plane`), a model (`mesh`), a river that follows a Spline "
             "(`spline`) or the open sea (`ocean`). The entity's Transform sets the still level (its y) and, for a "
             "plane, the centre, yaw and scale of the rectangle. The surface is a sum of Gerstner waves "
             "(docs/OUTDOORS.md, "
             "\"Water\"): the waves are the same in the whole world, are computed by the CPU and the GPU from the same "
             "numbers and are deterministic (a replay gives the same sea). `water.sample` asks where the surface is "
             "at a point. The renderer draws every shape (docs/rendering/RENDERING_3D_WATER.md), the ocean out to the "
             "camera's far plane with a level of detail that follows `waterDetail`; with the scene depth (not on the "
             "lowest graphics preset) the surface also shows the depth colour, absorption, refraction, shore foam and "
             "caustics, and the view from under the surface is not drawn yet. Several Water may overlap: a "
             "point "
             "belongs to the lowest surface above it, else to the highest below it.",
             "3D")
            .enum_field(
                "shape", &Water::shape, {"plane", "mesh", "spline", "ocean"},
                "What the water covers. `plane`: a rectangle `size` around the entity (its yaw and scale turn "
                "and stretch it; the level is its y). `mesh`: the model `mesh` (covered like a plane of the "
                "model's bounds, at the entity's height; the renderer draws the model's own triangles, flattened "
                "to that height). `spline`: a river along the Spline of the entity "
                "`spline`, as wide as the curve times `widthScale`, at the height of the curve, flowing along "
                "it. `ocean`: everywhere, drawn from the camera to its far plane at the level of the entity's y (its "
                "x, z, "
                "turn and scale do not matter). Default plane.")
            .field("size", &Water::size,
                   "[x, z] metres of a `plane` (and of a `mesh` whose bounds are unknown), centred on the entity, "
                   "before its scale; each above 0 and at most 100000. Default [100, 100].")
            .asset_field("mesh", &Water::mesh, "mesh",
                         "Project-relative model whose footprint is the water (shape `mesh`). \"\" (default) = none.")
            .field("spline", &Water::spline,
                   "Shape `spline`: the id or name of the entity with the Spline the river follows. The river is as "
                   "high as the curve, as wide as the curve (times `widthScale`) and its current runs along the "
                   "curve's tangent at `flowSpeed`. Empty (default) = none.")
            .field("widthScale", &Water::widthScale,
                   "Shape `spline`: multiplies the width of the curve (0.01..100). 1 (default) = as wide as the "
                   "curve.")
            .range(0.01f, 100)
            .field("waveHeight", &Water::waveHeight,
                   "Lakes and rivers: height from trough to crest of the main wave, in metres, 0..50. The other waves "
                   "of the set are shorter and lower. 0 = a still surface. A wave cannot be steeper than 0.25 of its "
                   "length: a taller one is cut. Default 0.4.")
            .range(0, 50)
            .field("waveLength", &Water::waveLength,
                   "Lakes and rivers: distance between two crests of the main wave, in metres, 0.1..2000. Default 12.")
            .range(0.1f, 2000)
            .field("waveDirection", &Water::waveDirection,
                   "Lakes and rivers: the way the main wave travels, degrees from +X towards +Z (90 = +Z); the other "
                   "waves turn up to 55 degrees away from it. Also the way a `plane` or `mesh` flows when flowSpeed "
                   "is not 0 (a river's flow follows its curve instead). Default 0.")
            .field("choppiness", &Water::choppiness,
                   "0..1: how sharp the crests are (the Gerstner steepness: the waves push points of the surface "
                   "sideways, so crests are pointed and troughs flat). 0 = round sine waves, 1 = crests about to fold "
                   "over. Also the share of the surface the foam covers. Default 0.5.")
            .range(0, 1)
            .field("waveCount", &Water::waveCount,
                   "Lakes and rivers: how many waves are summed, 1..8. More waves look less regular and cost a little "
                   "more. The first waves do not change when the count does. Default 4.")
            .range(1, 8)
            .field("seed", &Water::seed,
                   "Seeds the directions, wavelengths and phases of the waves (and the ocean's phases): the same seed "
                   "gives the same sea on every machine, another seed another one. Default 1.")
            .field("flowSpeed", &Water::flowSpeed,
                   "Metres per second the current runs, -50..50 (negative = against the curve). A river follows its "
                   "Spline; Plane and Mesh flow along `waveDirection`; the Ocean has no current. The current is what "
                   "water.sample reports as "
                   "`flow` and what a Buoyancy's flowForce scales; the waves themselves do not travel with it. "
                   "Default 0.")
            .range(-50, 50)
            .field("windSpeed", &Water::windSpeed,
                   "Ocean: the wind that raises the sea, in metres per second, 0..200 (a gale is 20, a storm 30). "
                   "NEGATIVE (-1) = read the scene's wind (SceneSettings.wind, which Weather also drives) times "
                   "sceneWind, so the sea grows with the storm. Default 10.")
            .range(-1, 200)
            .field(
                "windDirection", &Water::windDirection,
                "Ocean: the way the wind blows, degrees from +X towards +Z, 0..360. NEGATIVE (-1) = the direction of "
                "the scene's wind (0 while it is calm). The waves travel up to 85 degrees away from it. Default 0.")
            .range(-1, 360)
            .field("fetch", &Water::fetch,
                   "Ocean: kilometres of open water the wind has blown over, 0.1..10000. A short fetch (a bay: 5) is a "
                   "short, steep sea, a long one (200 and more) a fully developed one with long waves. Default 100.")
            .range(0.1f, 10000)
            .field("swellHeight", &Water::swellHeight,
                   "Ocean: height from trough to crest of the swell, the long regular waves that arrive from far away "
                   "whatever the wind does, in metres, 0..30. 0 (default) = no swell. The swell uses 2 of "
                   "oceanWaveCount.")
            .range(0, 30)
            .field("swellDirection", &Water::swellDirection,
                   "Ocean: the way the swell travels, degrees from +X towards +Z. Default 0.")
            .field("swellLength", &Water::swellLength,
                   "Ocean: distance between two crests of the swell, in metres, 5..1000. Default 150.")
            .range(5, 1000)
            .field(
                "whitecaps", &Water::whitecaps,
                "Ocean: 0..1, how readily the crests of the sea break into foam. The share of the surface in foam "
                "grows with "
                "the wind: none under 3 m/s, up to 60% of it at 22 m/s and over with whitecaps 1 "
                "(water_whitecap_coverage); "
                "the foam sits where the waves fold, and `foamAmount` is how white it is (0.5 and over: fully). 0 = a "
                "sea with no foam whatever the wind. Default 0.5.")
            .range(0, 1)
            .field("oceanWaveCount", &Water::oceanWaveCount,
                   "Ocean: how many waves the CPU and the vertex shader sum, 4..32, the swell's included: they sample "
                   "the wind's spectrum from 1 m to 1 km waves. More is a richer sea and more work for every "
                   "water.sample, every floating point and every vertex of the ocean (the short waves fade with the "
                   "distance, the long ones reach the horizon). Default 16.")
            .range(4, 32)
            .field("shallowColor", &Water::shallowColor,
                   "Look: the colour of the water seen from above (the surface looking down: it mixes into "
                   "`deepColor` as the view turns towards the horizon). Default a turquoise.")
            .field("deepColor", &Water::deepColor,
                   "Look: the colour of the surface seen at a grazing angle (it mixes with `shallowColor` by "
                   "the angle of the view). Default a dark blue.")
            .field("absorption", &Water::absorption,
                   "Look: [r, g, b] how fast each colour fades with the depth, per metre of water (red goes first), "
                   "0..100: what is under the water is multiplied by exp(-absorption * metres of water along the "
                   "view). Needs the scene depth (docs/rendering/RENDERING_3D_WATER.md); without it the surface "
                   "does not know how deep it is. A camera under the surface uses the same numbers along its "
                   "view. Default [0.4, 0.08, 0.04].")
            .field("clarity", &Water::clarity,
                   "Look: metres a diver sees through the water before it is murky, 0.05..1000: the water turns from "
                   "`shallowColor` to `deepColor` and hides what is under it over about this many metres. Needs the "
                   "scene depth. Default 8.")
            .range(0.05f, 1000)
            .field("foamColor", &Water::foamColor, "Look: the colour of the foam the crests carry. Default white.")
            .field("shoreFoamWidth", &Water::shoreFoamWidth,
                   "Look: metres of foam where the water meets the shore (where what is under the surface comes within "
                   "this many metres of it), 0..20. 0 = none. Needs the scene depth. Default 0.6.")
            .range(0, 20)
            .field("foamAmount", &Water::foamAmount,
                   "Look: 0..1, how much foam the crests carry. An ocean counts it double (0.5 and over: the foam of "
                   "its whitecaps is fully white). Default 0.5.")
            .range(0, 1)
            .field("refraction", &Water::refraction,
                   "Look: 0..1, how much what is under the water is bent by the slope of the waves (0 = seen straight "
                   "through). Needs the scene depth and the copy of the opaque picture. Default 0.6.")
            .range(0, 1)
            .field(
                "reflection", &Water::reflection,
                "Look: 0..1, the strength of the mirror: the scene's meshes seen in the surface (a screen-space "
                "reflection of the opaque picture, where the quality's ssr is on and the frame has the depth), else "
                "the reflection probes that reach the water and the sky, and the sun's glint (at grazing angles most "
                "of it); 0 = no specular reflection. Default 1.")
            .range(0, 1)
            .field("caustics", &Water::caustics,
                   "Look: 0..1, the strength of the light patterns the waves throw on the bottom; they follow the "
                   "sun (the directional Light that casts shadows, else the brightest one) and fade with the depth. "
                   "Needs the scene depth and the copy "
                   "of the opaque picture. Default 0.5.")
            .range(0, 1)
            .field(
                "underwaterColor", &Water::underwaterColor,
                "Look: the colour of the fog a perspective 3D camera under the surface sees (what the water scatters "
                "toward it, thinned by the light that reaches that depth). Drawn by the underwater view, which "
                "needs the scene depth (docs/rendering/RENDERING_3D_WATER.md, \"The underwater view\"). Default a "
                "blue green.")
            .field("underwaterFogDensity", &Water::underwaterFogDensity,
                   "Look: how thick that fog is, per metre, 0..5: the share of the light that is scattered, and "
                   "so the distance that is seen under water, falls as exp(-density * metres). 0 = no fog (the "
                   "absorption still tints). Default 0.08.")
            .range(0, 5)
            .field(
                "ripples", &Water::ripples,
                "true (default): bodies that enter, leave or move through the surface (a RigidBody3D with its "
                "Collider3D, a "
                "CharacterController3D; not triggers) leave ripples that bend the water's normal near them: a splash "
                "at a crossing, stronger the faster the body goes, and a wake while it moves through the surface. "
                "Only the picture changes: water.sample, Buoyancy and the physics do not see the ripples. The ripples "
                "live in a 32 m square around the camera. They are not drawn where the GPU cannot sample RGBA32F "
                "(the engine logs a warning once when that is the case), nor at the low graphics preset (it has no "
                "waterDepth). The command water.ripple asks for one from a script. false = this surface takes none.")
            .field("nearDetail", &Water::nearDetail,
                   "Ocean only, 0..2: finer patches near the camera, each step halving the spacing of the surface's "
                   "vertices there (0.5 m at full water quality, then 0.25 m and 0.125 m), so the short waves (the FFT "
                   "tile's above all) move the surface instead of only its normal. More triangles: the whole quadtree "
                   "reaches farther at each step. Picture only: water.sample and Buoyancy do not change. 0 (default) = "
                   "off.")
            .range(0, 2)
            .field("castShadows", &Water::castShadows,
                   "true: the water surface casts shadows. Default false: water does not shade what is under it.")
            .field("receiveShadows", &Water::receiveShadows,
                   "true (default): the surface receives shadows from shadow-casting lights.")
            .field("sceneWind", &Water::sceneWind,
                   "0..4: multiplies the scene wind where this Water reads it (an ocean with windSpeed or "
                   "windDirection negative). 0 = reads none: a calm sea. Default 1. docs/OUTDOORS.md, \"Wind\".")
            .range(0, 4);

    if (feature_on(fs, Feature::Physics3D))
        r.add<Buoyancy>(
             "Buoyancy",
             "How a RigidBody3D floats: every fixed step the engine pushes each sample point under the surface of a "
             "Water up in proportion to how deep it is (Archimedes: the water displaced weighs `waterDensity`), at "
             "the point, so the body rights itself and rolls with the waves; the water slows the body "
             "(`linearDrag`, `angularDrag`, only while it is under) and a river's current pushes it (`flowForce`). "
             "For a dynamic RigidBody3D, usually with a Collider3D on the same entity (it gives the default points "
             "and volume). `buoyancyScale` 0 switches it off. `water.sample` reports the surface a point sees. "
             "docs/WATER_PHYSICS.md.",
             "3D")
            .field(
                "points", &Buoyancy::points,
                "Array of at most 64 local offsets [x, y, z] (metres, rotated and scaled with the entity) where the "
                "body samples the water: a boat wants 4 to 8 around the hull, at the bottom of it. [] (default) = the "
                "four bottom corners of the Collider3D's bounding box (a sphere: its bottom pole).")
            .elements("vec3")
            .field("volume", &Buoyancy::volume,
                   "Cubic metres the body displaces when fully under, 0..100000. 0 (default) = the volume of the "
                   "Collider3D.")
            .range(0, 100000)
            .field("waterDensity", &Buoyancy::waterDensity,
                   "Kilograms per cubic metre of the water, 1..20000. 1000 (default) = fresh water, 1025 = the sea. A "
                   "body lighter than this floats.")
            .range(1, 20000)
            .field(
                "buoyancyScale", &Buoyancy::buoyancyScale,
                "Multiplies the lift, 0..10. 1 (default) = physical; more floats higher, 0 = no lift and no drag: the "
                "body ignores the water.")
            .range(0, 10)
            .field("linearDrag", &Buoyancy::linearDrag,
                   "How strongly the water slows the body's movement through it, per second, 0..100. Default 1.")
            .range(0, 100)
            .field("angularDrag", &Buoyancy::angularDrag,
                   "How strongly the water slows its spin, per second, 0..100. Default 0.5.")
            .range(0, 100)
            .field("flowForce", &Buoyancy::flowForce,
                   "0..10: how much the current of the Water (a river's flowSpeed) pushes the body. 0 = it is not "
                   "carried. Default 1.")
            .range(0, 10)
            .field("water", &Buoyancy::water,
                   "The entity of the Water that holds this body up (its id or name). Empty (default) = any Water that "
                   "covers the point.")
            .field("hullDrag", &Buoyancy::hullDrag,
                   "[side, up, long]: times linearDrag along the body's own x, y and z, each 0..100. [1, 1, 1] "
                   "(default) = the water slows it alike every way, through its centre. Otherwise the up part "
                   "acts at the float points in the water, so it damps pitching and rolling too. A boat: high to the "
                   "side (a keel) and up, low along, for example [10, 8, 1].")
            .field("planingLift", &Buoyancy::planingLift,
                   "Square metres of planing surface, 0..10000: moving ahead (along -Z) through the water, the bow is "
                   "lifted by half waterDensity times this times the speed squared, at most a quarter of the weight, "
                   "so a fast hull rides higher, bow up (to about 6 degrees). 0 (default) = none.")
            .range(0, 10000);
}

// ---- the world query ---------------------------------------------------------------------------------------------------------

struct WaterCacheAccess {
    // Forgets everything when the cache last served another World.
    static void bind(WaterCache& c, const World& world) {
        const std::weak_ptr<const void> now = world.lifetime();
        if (c.world_.owner_before(now) || now.owner_before(c.world_)) {
            c.curves_.clear();
            c.sets_.clear();
            c.world_ = now;
        }
    }

    static const SplineCurve* curve(WaterCache& c, const World& world, Entity spline) {
        const Spline* sp = world.get<Spline>(spline);
        if (!sp) return nullptr;
        const std::uint64_t rev = world.entity_revision(spline);
        auto it = c.curves_.find(spline.bits());
        if (it == c.curves_.end() || it->second.revision != rev || !it->second.curve) {
            if (it == c.curves_.end() && c.curves_.size() >= kMaxCachedCurves) {
                auto oldest = c.curves_.begin();
                for (auto i = c.curves_.begin(); i != c.curves_.end(); ++i)
                    if (i->second.used < oldest->second.used) oldest = i;
                c.curves_.erase(oldest);
            }
            WaterCache::CurveEntry entry;
            entry.revision = rev;
            entry.curve = std::make_shared<const SplineCurve>(build_spline_curve(*sp));
            ++c.curveBuilds_;
            it = c.curves_.insert_or_assign(spline.bits(), std::move(entry)).first;
        }
        it->second.used = ++c.tick_;
        return it->second.curve.get();
    }

    // The wave set of a Water, rebuilt when a number it depends on changed (compared by value: a script or the editor may write the
    // component without bumping its revision).
    static const WaterWaveSet& set(WaterCache& c, Entity e, const Water& w, const WindField& wind) {
        double speed = 0.0, dir = 0.0;
        resolve_wind(w, wind, speed, dir);
        std::uint64_t key[1] = {0};
        // A fingerprint of every input of water_wave_set, from the bits of the numbers.
        const double inputs[] = {double(int(w.shape)),
                                 double(w.waveHeight),
                                 double(w.waveLength),
                                 double(w.waveDirection),
                                 double(w.choppiness),
                                 double(w.waveCount),
                                 double(w.seed),
                                 double(w.flowSpeed),
                                 speed,
                                 dir,
                                 double(w.fetch),
                                 double(w.swellHeight),
                                 double(w.swellDirection),
                                 double(w.swellLength),
                                 double(w.oceanWaveCount)};
        std::uint64_t h = 0xCBF29CE484222325ULL;
        for (const double v : inputs) {
            std::uint64_t bits;
            std::memcpy(&bits, &v, sizeof bits);
            h = (h ^ bits) * 0x100000001B3ULL;
            h ^= h >> 29;
        }
        key[0] = h;
        auto it = c.sets_.find(e.bits());
        if (it == c.sets_.end() || it->second.windKey != key[0]) {
            if (it == c.sets_.end() && c.sets_.size() >= kMaxCachedSets) c.sets_.clear();
            WaterCache::SetEntry entry;
            entry.windKey = key[0];
            // The wind is resolved already: a calm WindField with the speed and direction of the key would give the same set, but the
            // set is built from the component and the real wind, which is what the key stands for.
            entry.set = water_wave_set(w, wind);
            ++c.setBuilds_;
            it = c.sets_.insert_or_assign(e.bits(), std::move(entry)).first;
        }
        return it->second.set;
    }
};

void WaterCache::clear() {
    curves_.clear();
    sets_.clear();
    world_.reset();
}

bool WaterRippleQueue::push(const WaterRippleRequest& request) {
    const std::lock_guard<std::mutex> lock(mutex_);
    // Nothing else empties the queue in a run with no renderer: the requests too old to be drawn go here.
    const double oldest = request.time - kWaterRippleMaxAge;
    std::erase_if(requests_, [&](const WaterRippleRequest& r) { return r.time < oldest; });
    if (requests_.size() >= std::size_t(kWaterRippleQueueMax)) {
        ++dropped_;
        return false;
    }
    requests_.push_back(request);
    return true;
}

std::vector<WaterRippleRequest> WaterRippleQueue::take() {
    const std::lock_guard<std::mutex> lock(mutex_);
    std::vector<WaterRippleRequest> out;
    out.swap(requests_);
    return out;
}

void WaterRippleQueue::discard_before(double time) {
    const std::lock_guard<std::mutex> lock(mutex_);
    std::erase_if(requests_, [&](const WaterRippleRequest& r) { return r.time < time; });
}

void WaterRippleQueue::clear() {
    const std::lock_guard<std::mutex> lock(mutex_);
    requests_.clear();
}

std::size_t WaterRippleQueue::size() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return requests_.size();
}

std::uint64_t WaterRippleQueue::dropped() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return dropped_;
}

WaterRippleQueue& water_ripple_queue(World& world) { return *world.waterRipples_; }
const WaterRippleQueue& water_ripple_queue(const World& world) { return *world.waterRipples_; }

namespace {

struct Cover {
    bool covered = false;
    float level = 0.0f;
    bool hasFlow = false;
    Vec2 flow{};
};

// The rectangle of a plane (or a mesh) in the entity's frame: yaw and scale count, pitch and roll do not.
Cover cover_plane(const World& world, Entity e, const Water& w, Vec3 p, WaterCache& cache) {
    Cover c;
    const Mat4 m = world.world_matrix(e);
    const Vec3 t = m.translation();
    // the yaw of the entity: its local X axis flattened onto XZ (or its Z axis when X points up), and its scale: the 3D lengths of the axes,
    // so a pitched or rolled entity covers the same rectangle as a level one
    const double xx = m.at(0, 0), xy = m.at(0, 1), xz = m.at(0, 2);
    const double zx = m.at(2, 0), zy = m.at(2, 1), zz = m.at(2, 2);
    const double sx = std::sqrt(xx * xx + xy * xy + xz * xz), sz = std::sqrt(zx * zx + zy * zy + zz * zz);
    if (!(sx > 1e-6) || !(sz > 1e-6)) return c;
    double ax = xx, az = xz, bx = 0.0, bz = 0.0;
    double hx = std::sqrt(ax * ax + az * az);
    if (hx > 1e-6 * sx) {
        ax /= hx;
        az /= hx;
        bx = -az;  // Z = X turned by 90 degrees about +Y
        bz = ax;
        if (bx * zx + bz * zz < 0.0) {  // a mirrored entity
            bx = -bx;
            bz = -bz;
        }
    } else {
        const double hz = std::sqrt(zx * zx + zz * zz);
        if (!(hz > 1e-6 * sz)) return c;
        bx = zx / hz;
        bz = zz / hz;
        ax = bz;
        az = -bx;
    }
    const double dx = double(p.x) - double(t.x), dz = double(p.z) - double(t.z);
    const double u = (dx * ax + dz * az) / sx;  // local x
    const double v = (dx * bx + dz * bz) / sz;  // local z
    double minX = -0.5 * double(w.size.x), maxX = 0.5 * double(w.size.x);
    double minZ = -0.5 * double(w.size.y), maxZ = 0.5 * double(w.size.y);
    if (w.shape == WaterShape::Mesh && !w.mesh.empty() && cache.meshBounds) {
        Vec3 lo{}, hi{};
        if (cache.meshBounds(w.mesh, lo, hi) && std::isfinite(lo.x + lo.z + hi.x + hi.z)) {
            minX = lo.x;
            maxX = hi.x;
            minZ = lo.z;
            maxZ = hi.z;
        }
    }
    c.covered = u >= minX && u <= maxX && v >= minZ && v <= maxZ;
    c.level = t.y;
    return c;
}

Cover cover_spline(const World& world, const Water& w, Vec3 p, WaterCache& cache) {
    Cover c;
    const Entity se = w.spline;
    if (se.is_null() || !world.alive(se) || world.pending_destroy(se)) return c;
    const SplineCurve* curve = WaterCacheAccess::curve(cache, world, se);
    if (!curve || curve->twoD || curve->table.empty()) return c;
    const Mat4 m = world.world_matrix(se);
    const Mat4 inv = m.inverse();
    Vec3 q = inv.transform_point(p);
    SplineNearest near = spline_nearest(*curve, q);
    q.y = near.position.y;  // the nearest point in the horizontal sense: ask again at the height of the first answer
    near = spline_nearest(*curve, q);
    const SplineSample s = spline_sample(*curve, near.distance);
    const Vec3 wp = m.transform_point(near.position);
    const double dx = double(p.x) - double(wp.x), dz = double(p.z) - double(wp.z);
    const Vec3 side = m.transform_dir(s.right);
    const double half = 0.5 * double(s.width) * double(std::max(w.widthScale, 0.0f)) * double(length(side));
    c.covered = std::isfinite(wp.y) && dx * dx + dz * dz <= half * half;
    c.level = wp.y;
    const Vec3 tangent = m.transform_dir(s.tangent);
    const double th = double(tangent.x) * double(tangent.x) + double(tangent.z) * double(tangent.z);
    const double flow = clampd(finite_or(w.flowSpeed, 0.0), -50.0, 50.0);
    c.hasFlow = true;
    if (th > 1e-12) {
        const double inv_len = flow / det::f64::sqrt(th);
        c.flow = {float(double(tangent.x) * inv_len), float(double(tangent.z) * inv_len)};
    }
    return c;
}

}  // namespace

void water_sample_many(const World& world, std::span<const Vec3> points, std::span<std::optional<WaterSample>> out,
                       WaterCache* cachePtr) {
    thread_local WaterCache local;
    WaterCache& cache = cachePtr ? *cachePtr : local;
    for (std::optional<WaterSample>& o : out) o.reset();
    const std::size_t count = std::min(points.size(), out.size());
    if (count == 0) return;
    WaterCacheAccess::bind(cache, world);
    // What every point shares is found once: the waters, the clock and the wind.
    const std::vector<Entity> waters = world.entities_with<Water>();
    if (waters.empty()) return;
    const double time = world.time();
    const WindField wind = scene_wind_field(world.settings(), time);
    // The wave set of each Water in absolute coordinates (after a floating-origin rebase the same point of the world has the same
    // surface), made the first time a point is covered by it.
    std::vector<std::optional<WaterWaveSet>> shifted(waters.size());
    for (std::size_t n = 0; n < count; ++n) {
        const Vec3 worldPos = points[n];
        if (!std::isfinite(worldPos.x) || !std::isfinite(worldPos.y) || !std::isfinite(worldPos.z)) continue;
        std::optional<WaterSample> above, below;  // the lowest surface at or above the point; the highest below it
        for (std::size_t k = 0; k < waters.size(); ++k) {
            const Entity e = waters[k];
            if (!world.alive(e) || world.pending_destroy(e) || !world.active_in_hierarchy(e)) continue;
            const Water* w = world.get<Water>(e);
            if (!w) continue;
            Cover c;
            switch (w->shape) {
                case WaterShape::Plane:
                case WaterShape::Mesh: c = cover_plane(world, e, *w, worldPos, cache); break;
                case WaterShape::Spline: c = cover_spline(world, *w, worldPos, cache); break;
                case WaterShape::Ocean:
                    c.covered = true;
                    c.level = world.world_matrix(e).translation().y;
                    break;
            }
            if (!c.covered) continue;
            if (!shifted[k])
                shifted[k] =
                    water_waves_shifted(WaterCacheAccess::set(cache, e, *w, wind), world.origin().x, world.origin().z);
            WaterWaveSet set = *shifted[k];
            set.level = c.level;
            if (c.hasFlow) set.flow = c.flow;
            WaterSample s = water_sample_waves(set, worldPos.x, worldPos.z, time);
            s.water = e;
            if (s.height >= worldPos.y) {
                if (!above || s.height < above->height) above = s;
            } else if (!below || s.height > below->height) {
                below = s;
            }
        }
        out[n] = above ? above : below;
    }
}

std::optional<WaterSample> water_sample_at(const World& world, Vec3 worldPos, WaterCache* cache) {
    std::optional<WaterSample> out;
    water_sample_many(world, std::span<const Vec3>(&worldPos, 1), std::span<std::optional<WaterSample>>(&out, 1),
                      cache);
    return out;
}

}  // namespace fa
