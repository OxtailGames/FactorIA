#include "ocean_lod.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <numeric>

namespace fa::render {

namespace {

float smooth_step(float a, float b, float x) {
    const float t = std::clamp((x - a) / std::max(b - a, 1e-6f), 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
}

// The distance from the camera to the footprint of a node, with the box lying at the still level: the camera's height counts.
float node_distance(Vec3 cam, float level, float x0, float z0, float size) {
    const float dx = std::max({x0 - cam.x, 0.0f, cam.x - (x0 + size)});
    const float dz = std::max({z0 - cam.z, 0.0f, cam.z - (z0 + size)});
    const float dy = cam.y - level;
    return std::sqrt(dx * dx + dy * dy + dz * dz);
}

}  // namespace

int ocean_patch_cells(float detail) {
    const double d = std::isfinite(detail) ? double(std::clamp(detail, 0.0f, 1.0f)) : 1.0;
    return 2 * std::clamp(int(std::lround(8.0 * d)), 4, 8);
}

float ocean_node_size(int level) {
    return std::ldexp(kOceanNodeSize, std::clamp(level, -kOceanMaxFineLevels, kOceanMaxLevel));
}

float ocean_range(int level, int fine) {
    fine = std::clamp(fine, 0, kOceanMaxFineLevels);
    if (level < -fine) return 0.0f;  // the range under the finest level: nothing is finer
    return 6.0f * ocean_node_size(level) - 3.0f * ocean_node_size(-fine);
}

float ocean_morph_start(int level, int fine) {
    return 0.5f * (ocean_range(level - 1, fine) + ocean_range(level, fine));
}

float ocean_morph(int level, float distance, int fine) {
    const float start = ocean_morph_start(level, fine), end = ocean_range(level, fine);
    return std::clamp((distance - start) / (end - start), 0.0f, 1.0f);
}

void select_ocean_nodes(Vec3 camera, float level, float farDistance, float margin,
                        const std::function<bool(Vec3, Vec3)>& visible, OceanSelection& out, int fine) {
    fine = std::clamp(fine, 0, kOceanMaxFineLevels);
    out.nodes.clear();
    out.visited = 0;
    out.topLevel = 0;
    // Beyond it a float no longer holds the position of a vertex to a few centimetres (its step is 6 cm at 1e6 m, 1 m at 1e7 m). The world's
    // origin follows the camera (World::origin), so the camera of a frame is hundreds of kilometres from the local origin at most.
    constexpr float kLimit = 1.0e6f;
    if (!std::isfinite(camera.x + camera.y + camera.z + level + farDistance) || std::fabs(camera.x) > kLimit ||
        std::fabs(camera.z) > kLimit || std::fabs(camera.y) > kLimit || std::fabs(level) > kLimit)
        return;
    const float maxDist = std::clamp(farDistance, 1.0f, kOceanMaxDistance);
    int top = 0;
    while (top < kOceanMaxLevel && ocean_range(top, fine) < maxDist) ++top;
    out.topLevel = top;
    const float margin_y = std::max(margin, 0.0f);

    struct Walker {
        Vec3 cam;
        float level, maxDist, margin;
        const std::function<bool(Vec3, Vec3)>& visible;
        OceanSelection& out;
        int fine;
        void visit(int l, std::int32_t ix, std::int32_t iz) {
            ++out.visited;
            if (out.visited > std::uint32_t(8 * kOceanMaxNodes)) return;
            const float s = ocean_node_size(l);
            const OceanNode n{l, ix, iz};
            const float x0 = n.x0(), z0 = n.z0();
            const float d = node_distance(cam, level, x0, z0, s);
            if (d > maxDist) return;
            if (visible && !visible(Vec3{x0, level - margin, z0}, Vec3{x0 + s, level + margin, z0 + s})) return;
            if (l > -fine && d < ocean_range(l - 1, fine)) {
                for (int dz = 0; dz < 2; ++dz)
                    for (int dx = 0; dx < 2; ++dx) visit(l - 1, ix * 2 + dx, iz * 2 + dz);
                return;
            }
            if (out.nodes.size() < std::size_t(kOceanMaxNodes)) out.nodes.push_back(n);
        }
    } walker{camera, level, maxDist, margin_y, visible, out, fine};

    const double s = double(ocean_node_size(top));
    const std::int32_t ix0 = std::int32_t(std::floor((double(camera.x) - double(maxDist)) / s)),
                       ix1 = std::int32_t(std::floor((double(camera.x) + double(maxDist)) / s)),
                       iz0 = std::int32_t(std::floor((double(camera.z) - double(maxDist)) / s)),
                       iz1 = std::int32_t(std::floor((double(camera.z) + double(maxDist)) / s));
    for (std::int32_t iz = iz0; iz <= iz1; ++iz)
        for (std::int32_t ix = ix0; ix <= ix1; ++ix) walker.visit(top, ix, iz);
}

// ---- the vertex stage, on the CPU --------------------------------------------------------------------------------------------

Vec3 ocean_displacement(const OceanVertexParams& p, Vec2 rest, float dist) {
    Vec3 d{0, 0, 0};
    if (!p.pack) return d;
    const int count = std::clamp(int(p.pack[0]), 0, kWaterMaxWaves);
    const float cells = float(std::max(p.patchCells, 2));
    for (int i = 0; i < count; ++i) {
        const float* a = p.pack + 4 * (kWaterPackHeaderVec4 + kWaterPackWaveVec4 * i);
        const float* b = a + 4;
        const float len = std::max(a[2], 0.001f);
        const float f =
            1.0f - smooth_step(kOceanVertexFadeStart * cells * len, kOceanVertexFadeEnd * cells * len, dist);
        if (f <= 0.0f) continue;
        const float k = 6.28318530717959f / len;
        const float theta = k * (a[0] * rest.x + a[1] * rest.y) - b[1] * k * p.time + b[2];
        const float qa = b[0] * a[3] * f;
        const float c = std::cos(theta);
        d.x += qa * a[0] * c;
        d.z += qa * a[1] * c;
        d.y += a[3] * f * std::sin(theta);
    }
    return d;
}

namespace {

// The world position of the lattice point (x, z) after the waves.
Vec3 displaced(const OceanVertexParams& p, float x, float z) {
    const float dist = length(Vec3{x, p.level, z} - p.camera);
    const Vec3 d = ocean_displacement(p, Vec2{x - p.anchorX, z - p.anchorZ}, dist);
    return Vec3{x + d.x, p.level + d.y, z + d.z};
}

struct Lattice {
    float x, z, cell;
    float morph;
    Vec2 partnerA, partnerB;  // the two lattice points of the coarse edge this vertex morphs toward (when morph > 0)
};

Lattice lattice_of(const OceanVertexParams& p, const OceanNode& node, int gx, int gz) {
    Lattice l{};
    const float cells = float(std::max(p.patchCells, 2));
    const float size = node.size();
    l.cell = size / cells;
    l.x = node.x0() + size * (float(gx) / cells);
    l.z = node.z0() + size * (float(gz) / cells);
    const bool oddX = (gx & 1) != 0, oddZ = (gz & 1) != 0;
    l.morph = 0.0f;
    if (oddX || oddZ) l.morph = ocean_morph(node.level, length(Vec3{l.x, p.level, l.z} - p.camera), p.fineLevels);
    if (oddX && oddZ) {  // the diagonal of the cell (the patch cuts its cells from the low corner to the high one)
        l.partnerA = {l.x - l.cell, l.z - l.cell};
        l.partnerB = {l.x + l.cell, l.z + l.cell};
    } else if (oddX) {
        l.partnerA = {l.x - l.cell, l.z};
        l.partnerB = {l.x + l.cell, l.z};
    } else {
        l.partnerA = {l.x, l.z - l.cell};
        l.partnerB = {l.x, l.z + l.cell};
    }
    return l;
}

}  // namespace

Vec2 ocean_vertex_lattice(const OceanVertexParams& p, const OceanNode& node, int gx, int gz) {
    const Lattice l = lattice_of(p, node, gx, gz);
    return Vec2{l.x + (0.5f * (l.partnerA.x + l.partnerB.x) - l.x) * l.morph,
                l.z + (0.5f * (l.partnerA.y + l.partnerB.y) - l.z) * l.morph};
}

Vec3 ocean_vertex_position(const OceanVertexParams& p, const OceanNode& node, int gx, int gz, float* morph) {
    const Lattice l = lattice_of(p, node, gx, gz);
    if (morph) *morph = l.morph;
    if (l.morph < 1e-4f) return displaced(p, l.x, l.z);
    const Vec3 a = displaced(p, l.partnerA.x, l.partnerA.y), b = displaced(p, l.partnerB.x, l.partnerB.y);
    const Vec3 coarse = (a + b) * 0.5f;
    if (l.morph > 0.9999f) return coarse;
    const Vec3 fine = displaced(p, l.x, l.z);
    return fine + (coarse - fine) * l.morph;
}

// ---- the waves and the foam --------------------------------------------------------------------------------------------------

WaterWaveSet ocean_gpu_set(const WaterWaveSet& set) {
    WaterWaveSet out = set;
    const int n = std::clamp(set.count, 0, kWaterMaxWaves);
    std::array<int, kWaterMaxWaves> order{};
    std::iota(order.begin(), order.begin() + n, 0);
    auto weight = [&](int i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        return std::fabs(w.amplitude) / std::max(w.wavelength, 0.001f);
    };
    std::stable_sort(order.begin(), order.begin() + n, [&](int a, int b) { return weight(a) > weight(b); });
    for (int i = 0; i < n; ++i) out.waves[std::size_t(i)] = set.waves[std::size_t(order[std::size_t(i)])];
    return out;
}

namespace {
// The z with P(X > z) = p for a standard normal X (Abramowitz and Stegun 26.2.23, error under 5e-4).
double upper_quantile(double p) {
    p = std::clamp(p, 1e-4, 1.0 - 1e-4);
    const bool flip = p > 0.5;
    const double q = flip ? 1.0 - p : p;
    const double t = std::sqrt(-2.0 * std::log(q));
    const double z = t - (2.515517 + 0.802853 * t + 0.010328 * t * t) /
                             (1.0 + 1.432788 * t + 0.189269 * t * t + 0.001308 * t * t * t);
    return flip ? -z : z;
}
}  // namespace

OceanFoamPlan ocean_foam_plan(const WaterWaveSet& set, float coverage) {
    OceanFoamPlan plan;
    double sum = 0.0;
    const int n = std::clamp(set.count, 0, kWaterMaxWaves);
    for (int i = 0; i < n; ++i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        const double qak =
            double(w.steepness) * double(w.amplitude) * (6.283185307179586 / double(std::max(w.wavelength, 0.001f)));
        sum += qak * qak;
    }
    plan.variance = float(0.5 * sum);
    plan.coverage = std::isfinite(coverage) ? std::clamp(coverage, 0.0f, 1.0f) : 0.0f;
    const double sigma = std::sqrt(double(plan.variance));
    if (plan.coverage < 1e-3f || sigma < 1e-6) return plan;  // no foam: the threshold stays far below any jacobian
    plan.threshold = float(1.0 - sigma * upper_quantile(double(plan.coverage)));
    plan.width = float(std::max(0.5 * sigma, 0.02));
    return plan;
}

}  // namespace fa::render
