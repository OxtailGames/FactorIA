#include "streaming_wants.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <limits>

#include "mesh_batch.h"

namespace fa::render {
namespace {

// log2 of a density in bins of a quarter of an octave over [-16, 16).
constexpr int kBins = 128;
constexpr float kBinsPerOctave = 4.0f;
constexpr float kLowestOctave = -16.0f;

struct Seen {
    bool perspective = false;
    float scale = 0;  // pixels per world unit: at distance 1 for a perspective camera
    float nearPlane = 0;
    float bias = 1;  // 2 ^ the camera's mip bias

    Seen(const CameraInfo& camera, int viewHeightPx)
        : perspective(camera.perspective), scale(std::abs(camera.proj.at(1, 1)) * 0.5f * float(viewHeightPx)),
          nearPlane(camera.nearPlane), bias(std::exp2(camera.mipBias)) {}

    // Pixels per world unit at `distance`; 0: as close as can be.
    float pixels(float distance) const {
        if (!perspective) return scale;
        // 0.7: a pixel at the corner of a wide view is nearer along the view axis than it is far.
        return distance > std::max(nearPlane, 0.0f) ? scale / (distance * 0.7f) : 0.0f;
    }
};

float axis_length(const Mat4& m, int axis) { return length(Vec3{m.at(axis, 0), m.at(axis, 1), m.at(axis, 2)}); }

// The uv a pixel covers on `item`'s part of density `density`, at the point of its box closest to the camera; 0: all.
float mesh_uv_per_pixel(const Seen& seen, const CameraInfo& camera, const MeshItem& item, float density) {
    if (density <= 0.0f || item.noCull || (item.material && item.material->ok)) return 0.0f;
    const Vec3 half = (item.bmax - item.bmin) * 0.5f;
    const Vec3 centre = item.model.transform_point((item.bmin + item.bmax) * 0.5f);
    const Mat4& m = item.model;
    const auto extent = [&](int row) {
        return std::abs(m.at(0, row)) * half.x + std::abs(m.at(1, row)) * half.y + std::abs(m.at(2, row)) * half.z;
    };
    const Vec3 to = camera.position - centre;
    const Vec3 outside{std::max(std::abs(to.x) - extent(0), 0.0f), std::max(std::abs(to.y) - extent(1), 0.0f),
                       std::max(std::abs(to.z) - extent(2), 0.0f)};
    const float pixels = seen.pixels(length(outside));
    const float size = std::max({axis_length(m, 0), axis_length(m, 1), axis_length(m, 2)});
    if (pixels <= 0.0f || size <= 0.0f) return 0.0f;
    const float tileX = std::abs(item.mr->uvScale.x), tileY = std::abs(item.mr->uvScale.y);
    const float tile = std::max(std::min(tileX, tileY), std::max(tileX, tileY) * 0.25f);
    const float uv = density * tile / size / pixels * seen.bias;
    return std::isfinite(uv) ? uv : 0.0f;
}

}  // namespace

float mesh_uv_density(const std::vector<MeshVertex>& vertices, const std::vector<std::uint32_t>& indices) {
    std::array<double, kBins> area{};
    double total = 0, degenerate = 0;
    for (std::size_t i = 0; i + 2 < indices.size(); i += 3) {
        if (indices[i] >= vertices.size() || indices[i + 1] >= vertices.size() || indices[i + 2] >= vertices.size())
            continue;
        const MeshVertex &a = vertices[indices[i]], &b = vertices[indices[i + 1]], &c = vertices[indices[i + 2]];
        const Vec3 e1{b.px - a.px, b.py - a.py, b.pz - a.pz}, e2{c.px - a.px, c.py - a.py, c.pz - a.pz};
        // The triangle in a frame of its own plane: e1 = (width, 0), e2 = (lean, height).
        const float width = length(e1);
        if (!(width > 0.0f) || !std::isfinite(width)) continue;
        const float lean = dot(e2, e1) / width;
        const float height = length(e2 - e1 * (lean / width));
        if (!(height > width * 1e-5f) || !std::isfinite(height)) continue;
        const double size = 0.5 * double(width) * double(height);
        total += size;
        // The Jacobian of uv over that frame, and its singular values.
        const float j00 = (b.u - a.u) / width, j10 = (b.v - a.v) / width;
        const float j01 = (c.u - a.u - j00 * lean) / height, j11 = (c.v - a.v - j10 * lean) / height;
        const float e = j00 * j00 + j10 * j10, f = j00 * j01 + j10 * j11, g = j01 * j01 + j11 * j11;
        const float largest = std::sqrt((e + g) * 0.5f + std::sqrt((e - g) * (e - g) * 0.25f + f * f));
        const float smallest = largest > 0.0f ? std::abs(j00 * j11 - j01 * j10) / largest : 0.0f;
        // A sampler with anisotropic filtering reads the level of the smaller axis, within its ratio.
        if (!(smallest > largest * 1e-3f) || !std::isfinite(largest)) {
            degenerate += size;
            continue;
        }
        const float density = std::max(smallest, largest * 0.25f);
        const float bin = std::floor((std::log2(density) - kLowestOctave) * kBinsPerOctave);
        area[std::size_t(std::clamp(bin, 0.0f, float(kBins - 1)))] += size;
    }
    if (!(total > 0) || degenerate > total * 0.01) return 0.0f;
    double below = 0;
    for (int bin = 0; bin < kBins; ++bin) {
        below += area[std::size_t(bin)];
        if (below >= (total - degenerate) * 0.05) return std::exp2(kLowestOctave + float(bin) / kBinsPerOctave);
    }
    return 0.0f;
}

void want_mesh_textures(Assets& assets, const CameraInfo& camera, int viewHeightPx, const MeshItem& item,
                        bool everyPart) {
    if (item.terrain || item.impostor || item.water || !item.mesh) return;
    const std::vector<SubMesh>& parts = item.lm.mesh ? item.lm.mesh->parts : item.mesh->parts;
    const Seen seen(camera, viewHeightPx);
    for (const SubMesh& part : parts) {
        if (!everyPart && !part.alphaClip) continue;
        const TextureAsset* maps[] = {item.tex ? item.tex : part.texture,
                                      item.normalTex ? item.normalTex : part.normalTex, part.mrTex, part.occlusionTex,
                                      part.emissiveTex};
        float uv = -1.0f;  // worked out for the first streamed map of the part
        for (const TextureAsset* map : maps) {
            if (!map || (!map->stream && !map->atlas)) continue;
            if (uv < 0.0f) uv = mesh_uv_per_pixel(seen, camera, item, part.uvDensity);
            assets.want_texture(map, uv);
        }
    }
}

void want_quad_textures(Assets& assets, const CameraInfo& camera, int heightPx, const QuadList& world,
                        const QuadList& screen) {
    for (const QuadItem& item : screen.items) {
        if (item.tex) assets.want_texture(item.tex, 0.0f);
        if (item.normal) assets.want_texture(item.normal, 0.0f);
        if (item.fx.emissiveMap) assets.want_texture(item.fx.emissiveMap, 0.0f);
    }
    const Seen seen(camera, heightPx);
    for (const QuadItem& item : world.items) {
        const auto streams = [](const TextureAsset* t) { return t && t->stream; };
        if (!streams(item.tex) && !streams(item.normal) && !streams(item.fx.emissiveMap)) continue;
        float uv = std::numeric_limits<float>::max();
        // A material may read any texel at any size, and an instanced draw places its quad itself.
        if (item.use || item.instances > 0) uv = 0.0f;
        const std::size_t end =
            std::min<std::size_t>(std::size_t(item.firstVert) + std::size_t(item.quadCount) * 4, world.raw.size());
        for (std::size_t q = item.firstVert; q + 3 < end && uv > 0.0f; q += 4) {
            const Vertex2D& a = world.raw[q];
            const float depth = dot(Vec3{a.x, a.y, a.z} - camera.position, camera.forward);
            const float pixels = seen.pixels(depth);
            // Two edges from the first corner; an edge with no uv along it says nothing.
            for (const Vertex2D* b : {&world.raw[q + 1], &world.raw[q + 3]}) {
                const float du = b->u - a.u, dv = b->v - a.v, texels = std::sqrt(du * du + dv * dv);
                if (!(texels > 0.0f)) continue;
                const float side = length(Vec3{b->x - a.x, b->y - a.y, b->z - a.z});
                const float per = side > 0.0f && pixels > 0.0f ? texels / side / pixels * seen.bias : 0.0f;
                uv = std::min(uv, std::isfinite(per) ? per : 0.0f);
            }
        }
        if (uv == std::numeric_limits<float>::max()) continue;  // nothing of it covers a pixel
        if (item.tex) assets.want_texture(item.tex, uv);
        if (item.normal) assets.want_texture(item.normal, uv);
        if (item.fx.emissiveMap) assets.want_texture(item.fx.emissiveMap, uv);
    }
}

}  // namespace fa::render
