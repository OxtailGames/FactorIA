#include "fa/scene/wind.h"

#include <algorithm>
#include <cmath>
#include <cstdint>

#include "fa/scene/components.h"

namespace fa {

namespace {

constexpr float kMaxWind = 1000.0f;        // metres per second, each component
constexpr double kGustCellMetres = 30.0;   // length of a gust along the wind
constexpr double kGustWidthMetres = 20.0;  // and across it

float finite_clamp(float v, float lo, float hi, float fallback) {
    return std::isfinite(v) ? std::clamp(v, lo, hi) : fallback;
}

// A hash of an integer lattice point to -1..1. Integer arithmetic only, so it is the same on every machine.
double lattice(std::int64_t i, std::int64_t j, std::uint32_t salt) {
    std::uint64_t h = std::uint64_t(i) * 0x9E3779B97F4A7C15ULL ^
                      (std::uint64_t(j) + 0x7F4A7C15ULL) * 0xC2B2AE3D27D4EB4FULL ^
                      std::uint64_t(salt) * 0x165667B19E3779F9ULL;
    h ^= h >> 32;
    h *= 0xD6E8FEB86659FD93ULL;
    h ^= h >> 32;
    h *= 0xD6E8FEB86659FD93ULL;
    h ^= h >> 32;
    return double(h >> 11) * (2.0 / 9007199254740992.0) - 1.0;  // 53 bits -> [-1, 1)
}

double fade(double t) { return t * t * t * (t * (t * 6.0 - 15.0) + 10.0); }

double value_noise(double u, double v, std::uint32_t salt) {
    const double fu = std::floor(u), fv = std::floor(v);
    const std::int64_t iu = std::int64_t(fu), iv = std::int64_t(fv);
    const double su = fade(u - fu), sv = fade(v - fv);
    const double a = lattice(iu, iv, salt), b = lattice(iu + 1, iv, salt);
    const double c = lattice(iu, iv + 1, salt), d = lattice(iu + 1, iv + 1, salt);
    const double x0 = a + (b - a) * su, x1 = c + (d - c) * su;
    return x0 + (x1 - x0) * sv;
}

}  // namespace

float wind_gust_noise(Vec3 position, Vec3 direction, double time, float gustFrequency) {
    if (!std::isfinite(position.x) || !std::isfinite(position.y) || !std::isfinite(position.z)) position = {};
    if (!std::isfinite(time)) time = 0.0;
    const float freq = finite_clamp(gustFrequency, 0.0f, 10.0f, 0.0f);
    const Vec3 side = cross(position, direction);
    // Along the wind the pattern slides back at gustFrequency * kGustCellMetres metres per second: the gusts travel with the wind.
    const double u =
        std::clamp(time * double(freq) - double(dot(position, direction)) / kGustCellMetres, -1.0e9, 1.0e9);
    const double v = std::clamp(double(side.y + side.z + 0.5f * side.x) / kGustWidthMetres, -1.0e9, 1.0e9);
    const double n = 0.65 * value_noise(u, v, 1) + 0.35 * value_noise(2.3 * u + 17.1, 2.3 * v + 3.7, 2);
    return float(std::clamp(n, -1.0, 1.0));
}

Vec3 WindField::at(Vec3 position) const {
    if (calm()) return {};
    if (!(gust > 0.0f)) return wind;
    const float speed = length(wind);
    const Vec3 dir = wind * (1.0f / speed);
    const float k = std::max(0.0f, 1.0f + gust * wind_gust_noise(position, dir, time, gustFrequency));
    return wind * k;
}

Vec3 WindField::at_2d(Vec3 position) const {
    const WindField flat{{wind.x, wind.y, 0.0f}, gust, gustFrequency, time};
    const float toMetres = 1.0f / kWind2DUnitsPerMetre;  // the gust noise is laid out in metres
    const Vec3 w = flat.at({position.x * toMetres, position.y * toMetres, 0.0f});
    return {w.x * kWind2DUnitsPerMetre, w.y * kWind2DUnitsPerMetre, 0.0f};
}

WindField scene_wind_field(const SceneSettings& settings, double time) {
    WindField f;
    f.wind = {finite_clamp(settings.wind.x, -kMaxWind, kMaxWind, 0.0f),
              finite_clamp(settings.wind.y, -kMaxWind, kMaxWind, 0.0f),
              finite_clamp(settings.wind.z, -kMaxWind, kMaxWind, 0.0f)};
    f.gust = finite_clamp(settings.windGust, 0.0f, 1.0f, 0.0f);
    f.gustFrequency = finite_clamp(settings.windGustFrequency, 0.0f, 10.0f, 0.25f);
    f.time = std::isfinite(time) ? time : 0.0;
    return f;
}

Vec3 scene_wind_at(const SceneSettings& settings, Vec3 position, double time) {
    return scene_wind_field(settings, time).at(position);
}

}  // namespace fa
