// M126.2: probe volumes, reading a baked one on the CPU (fa/scene/probe_volume.h).
#include "fa/scene/probe_volume.h"

#include <algorithm>
#include <cmath>

namespace fa {

namespace {

float ramp(float edge, float v) {
    const float t = saturate(v / edge);
    return t * t * (3.0f - 2.0f * t);
}

// The depth moments of a probe toward `direction`: bilinear over the octahedral map, whose border folds onto itself.
Vec2 moments(const float* depth, Vec3 direction) {
    const Vec2 e = probe_oct_encode(direction);
    const float x = (e.x * 0.5f + 0.5f) * float(kProbeDepthTexels) - 0.5f,
                y = (e.y * 0.5f + 0.5f) * float(kProbeDepthTexels) - 0.5f;
    const int x0 = int(std::floor(x)), y0 = int(std::floor(y));
    const float fx = x - float(x0), fy = y - float(y0);
    auto texel = [depth](int i, int j) {
        const int last = kProbeDepthTexels - 1;
        if (i < 0 || i > last) {  // past a side edge: the same edge, mirrored along it
            i = i < 0 ? 0 : last;
            j = last - j;
        }
        if (j < 0 || j > last) {
            j = j < 0 ? 0 : last;
            i = last - i;
        }
        const float* t = depth + 2 * (j * kProbeDepthTexels + i);
        return Vec2{t[0], t[1]};
    };
    const Vec2 a = texel(x0, y0), b = texel(x0 + 1, y0), c = texel(x0, y0 + 1), d = texel(x0 + 1, y0 + 1);
    const float wa = (1 - fx) * (1 - fy), wb = fx * (1 - fy), wc = (1 - fx) * fy, wd = fx * fy;
    return {a.x * wa + b.x * wb + c.x * wc + d.x * wd, a.y * wa + b.y * wb + c.y * wc + d.y * wd};
}

}  // namespace

ShL2 ProbeSkyTransfer::apply(const std::array<float, 9>& visibility) const {
    ShL2 out;
    for (int k = 0; k < 9; ++k) {
        for (std::size_t j = 0; j < 9; ++j) {
            const float v = visibility[j];
            out.c[k] += Vec3{m[k][j][0] * v, m[k][j][1] * v, m[k][j][2] * v};
        }
    }
    return out;
}

ProbeSkyTransfer probe_sky_transfer(const ShL2& sky) {
    // The integral of basis k times basis j times the sky over the sphere, on the texels of a small cube.
    constexpr int kSize = 8;
    ProbeSkyTransfer out;
    double sum[9][9][3] = {};
    double weight = 0;
    for (int f = 0; f < 6; ++f) {
        for (int y = 0; y < kSize; ++y) {
            for (int x = 0; x < kSize; ++x) {
                const float u = (2.0f * float(x) + 1.0f) / float(kSize) - 1.0f,
                            v = (2.0f * float(y) + 1.0f) / float(kSize) - 1.0f;
                const float side = (f & 1) != 0 ? -1.0f : 1.0f;
                Vec3 d = f < 2 ? Vec3{side, u, v} : (f < 4 ? Vec3{u, side, v} : Vec3{u, v, side});
                const float len = length(d);
                d = d / len;
                const double w = 1.0 / (double(len) * double(len) * double(len));
                float basis[9];
                sh_basis(d, basis);
                double radiance[3] = {};
                for (int i = 0; i < 9; ++i) {
                    radiance[0] += double(sky.c[i].x) * double(basis[i]);
                    radiance[1] += double(sky.c[i].y) * double(basis[i]);
                    radiance[2] += double(sky.c[i].z) * double(basis[i]);
                }
                for (double& r : radiance) r = std::max(r, 0.0);
                for (int k = 0; k < 9; ++k)
                    for (int j = 0; j < 9; ++j)
                        for (int c = 0; c < 3; ++c)
                            sum[k][j][c] += double(basis[k]) * double(basis[j]) * radiance[c] * w;
                weight += w;
            }
        }
    }
    const double norm = 4.0 * 3.14159265358979323846 / weight;
    for (int k = 0; k < 9; ++k)
        for (int j = 0; j < 9; ++j)
            for (int c = 0; c < 3; ++c) out.m[k][j][c] = float(sum[k][j][c] * norm);
    return out;
}

ProbeHourBlend probe_hour_blend(const std::vector<float>& hours, float hour) {
    ProbeHourBlend out;
    if (hours.size() < 2 || !std::isfinite(hour)) return out;
    float before = 25.0f, after = 25.0f;  // hours back to the set before, and ahead to the one after
    for (std::size_t i = 0; i < hours.size(); ++i) {
        float back = std::fmod(hour - hours[i], 24.0f);
        if (back < 0) back += 24.0f;
        float ahead = std::fmod(hours[i] - hour, 24.0f);
        if (ahead <= 0) ahead += 24.0f;
        if (back < before) {
            before = back;
            out.first = i;
        }
        if (ahead < after) {
            after = ahead;
            out.second = i;
        }
    }
    out.t = before + after > 0 ? before / (before + after) : 0.0f;
    return out;
}

ProbeVolumeRead probe_volume_read_baked(const ProbeVolumeData& volume) {
    ProbeVolumeRead out;
    out.intensity = volume.intensity;
    if (volume.skySeparate) out.sky = probe_sky_transfer(volume.bakedSky);
    return out;
}

ProbeVolumeSample sample_probe_volume(const ProbeVolumeData& v, Vec3 p, const ProbeHourBlend& hours,
                                      const ProbeSkyTransfer* sky) {
    ProbeVolumeSample out;
    const std::int32_t found = v.brick_at(p);
    if (found < 0) return out;
    const ProbeBrick& b = v.bricks[std::size_t(found)];
    const float cell = v.spacing(b.level);
    out.spacing = cell;
    const float pos[3] = {p.x, p.y, p.z};
    int at[3];
    float f[3];
    for (int a = 0; a < 3; ++a) {
        const float local = (pos[a] / v.minSpacing - kProbeLatticeShift - float(b.at[std::size_t(a)])) /
                            float(1 << b.level);
        at[a] = std::clamp(int(std::floor(local)), 0, kProbeBrickCells - 1);
        f[a] = saturate(local - float(at[a]));
    }
    const std::size_t sets = v.sets();
    const std::size_t h0 = std::min(hours.first, sets - 1), h1 = std::min(hours.second, sets - 1);
    ShL2 sum;
    std::array<float, 9> seen{};
    float total = 0;
    for (int k = 0; k < 8; ++k) {
        const int x = at[0] + (k & 1), y = at[1] + ((k >> 1) & 1), z = at[2] + ((k >> 2) & 1);
        const std::size_t probe = b.probes[std::size_t(x + kProbeBrickSide * (y + kProbeBrickSide * z))];
        float w = ((k & 1) ? f[0] : 1.0f - f[0]) * ((k & 2) ? f[1] : 1.0f - f[1]) * ((k & 4) ? f[2] : 1.0f - f[2]);
        if (!(w > 0.0f) || !v.valid[probe]) continue;
        // Chebyshev's visibility test on the depth map, as the shader of a realtime grid does it.
        const Vec3 to = p - v.position(probe);
        const float dist = length(to);
        if (dist > 1e-4f) {
            const Vec2 m = moments(v.depth.data() + probe * std::size_t(kProbeDepthFloats), to / dist);
            const float d = std::min(dist / v.maxDistance, 1.0f);
            if (d > m.x) {
                const float variance = std::max(m.y - m.x * m.x, 0.0f);
                const float dd = d - m.x;
                const float cheb = variance / std::max(variance + dd * dd, 1e-12f);
                w *= cheb * cheb * cheb;
            }
        }
        if (!(w > 0.0f)) continue;
        const ShL2& a = v.sh[probe * sets + h0];
        const ShL2& c = v.sh[probe * sets + h1];
        for (int n = 0; n < 9; ++n) sum.c[n] += (a.c[n] + (c.c[n] - a.c[n]) * hours.t) * w;
        if (v.skySeparate)
            for (std::size_t n = 0; n < 9; ++n) seen[n] += v.sky[probe][n] * w;
        total += w;
        ++out.probesUsed;
    }
    if (!(total > 1e-5f)) {
        out.probesUsed = 0;
        return out;
    }
    for (int n = 0; n < 9; ++n) out.sh.c[n] = sum.c[n] * (1.0f / total);
    if (v.skySeparate && sky != nullptr) {
        for (std::size_t n = 0; n < 9; ++n) seen[n] /= total;
        const ShL2 open = sky->apply(seen);
        for (int n = 0; n < 9; ++n) out.sh.c[n] += open.c[n];
    }
    out.coverage = ramp(0.02f, total);
    return out;
}

}  // namespace fa
