#include "fa/scene/terrain_relief.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/ktx2_file.h"

namespace fa {

namespace {

float number_in(const Json& o, const char* key, float fallback, float lo, float hi) {
    auto it = o.find(key);
    if (it == o.end() || !it->is_number()) return fallback;
    const double value = it->get<double>();
    return std::isfinite(value) ? float(std::clamp(value, double(lo), double(hi))) : fallback;
}

std::string text_in(const Json& o, const char* key) {
    auto it = o.find(key);
    return it != o.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// The next power of two from `v`, at most kTerrainReliefMaxSide.
int side_for(int v) {
    int s = 4;
    while (s < v && s < kTerrainReliefMaxSide) s *= 2;
    return s;
}

// `img` at `side` x `side` (bilinear, repeating; a larger picture is averaged down first, so no detail aliases).
std::vector<std::uint16_t> resampled(const GrayImage16& img, int side) {
    int w = img.width, h = img.height;
    std::vector<std::uint16_t> from = img.samples;
    // Halve while the picture is at least twice the target along an axis.
    while (w >= 2 * side || h >= 2 * side) {
        const int fx = w >= 2 * side ? 2 : 1, fy = h >= 2 * side ? 2 : 1;
        const int nw = w / fx, nh = h / fy;
        std::vector<std::uint16_t> to(std::size_t(nw) * std::size_t(nh));
        for (int y = 0; y < nh; ++y)
            for (int x = 0; x < nw; ++x) {
                std::uint32_t sum = 0;
                for (int j = 0; j < fy; ++j)
                    for (int i = 0; i < fx; ++i)
                        sum += from[std::size_t(y * fy + j) * std::size_t(w) + std::size_t(x * fx + i)];
                to[std::size_t(y) * std::size_t(nw) + std::size_t(x)] =
                    std::uint16_t((sum + std::uint32_t(fx * fy) / 2) / std::uint32_t(fx * fy));
            }
        from = std::move(to);
        w = nw;
        h = nh;
    }
    if (w == side && h == side) return from;
    std::vector<std::uint16_t> out(std::size_t(side) * std::size_t(side));
    auto wrap = [](int i, int n) { return ((i % n) + n) % n; };
    for (int y = 0; y < side; ++y)
        for (int x = 0; x < side; ++x) {
            const float sx = (float(x) + 0.5f) * float(w) / float(side) - 0.5f;
            const float sy = (float(y) + 0.5f) * float(h) / float(side) - 0.5f;
            const float ffx = std::floor(sx), ffy = std::floor(sy);
            const float tx = sx - ffx, ty = sy - ffy;
            const int x0 = wrap(int(ffx), w), x1 = wrap(int(ffx) + 1, w), y0 = wrap(int(ffy), h),
                      y1 = wrap(int(ffy) + 1, h);
            auto at = [&](int i, int j) { return float(from[std::size_t(j) * std::size_t(w) + std::size_t(i)]); };
            const float top = at(x0, y0) + (at(x1, y0) - at(x0, y0)) * tx;
            const float bottom = at(x0, y1) + (at(x1, y1) - at(x0, y1)) * tx;
            out[std::size_t(y) * std::size_t(side) + std::size_t(x)] =
                std::uint16_t(std::clamp(top + (bottom - top) * ty + 0.5f, 0.0f, 65535.0f));
        }
    return out;
}

}  // namespace

int terrain_relief_channel(const std::string& name) {
    if (name == "r") return 0;
    if (name == "g") return 1;
    if (name == "b") return 2;
    if (name == "a") return 3;
    return -1;
}

TerrainReliefLayers terrain_relief_layers(const Terrain3D& t) {
    TerrainReliefLayers out;
    if (!t.layers.is_array()) return out;
    out.count = int(std::min<std::size_t>(t.layers.size(), std::size_t(kMaxTerrainLayers)));
    for (int i = 0; i < out.count; ++i) {
        const Json& l = t.layers[std::size_t(i)];
        if (!l.is_object()) continue;
        TerrainReliefLayer& r = out.layer[std::size_t(i)];
        r.map = text_in(l, "displacementMap");
        r.channel = std::max(terrain_relief_channel(text_in(l, "displacementChannel")), 0);
        r.scale = number_in(l, "displacementScale", r.scale, -100.0f, 100.0f);
        r.middle = number_in(l, "displacementMiddle", r.middle, 0.0f, 1.0f);
        r.tileSize = number_in(l, "tileSize", r.tileSize, 0.01f, 100000.0f);
    }
    return out;
}

unsigned TerrainReliefLayers::mask() const {
    unsigned m = 0;
    for (int i = 0; i < count; ++i)
        if (!layer[std::size_t(i)].map.empty()) m |= 1u << i;
    return m;
}

float TerrainReliefLayers::amplitude() const {
    float a = 0.0f;
    for (int i = 0; i < count; ++i) {
        const TerrainReliefLayer& l = layer[std::size_t(i)];
        if (l.map.empty()) continue;
        a = std::max(a, std::fabs(l.scale) * std::max(l.middle, 1.0f - l.middle));
    }
    return a;
}

float TerrainReliefLayers::smallest_tile() const {
    float s = 0.0f;
    for (int i = 0; i < count; ++i) {
        const TerrainReliefLayer& l = layer[std::size_t(i)];
        if (l.map.empty()) continue;
        s = s > 0.0f ? std::min(s, l.tileSize) : l.tileSize;
    }
    return s;
}

std::size_t TerrainReliefMaps::bytes() const {
    std::size_t n = 0;
    for (const auto& l : levels) n += l.size() * sizeof(std::uint16_t);
    return n;
}

float TerrainReliefMaps::sample(int slice, float u, float v, float lod) const {
    if (levels.empty() || slice < 0 || slice >= slices) return 0.5f;
    auto bilinear = [&](int level) {
        const int n = side(level);
        // As the shader: the fraction first, so a far point keeps its precision, and texel centres at half texels.
        const float x = (u - std::floor(u)) * float(n) - 0.5f, y = (v - std::floor(v)) * float(n) - 0.5f;
        const float fx = std::floor(x), fy = std::floor(y);
        const float tx = x - fx, ty = y - fy;
        const int x0 = (int(fx) + n) % n, y0 = (int(fy) + n) % n, x1 = (x0 + 1) % n, y1 = (y0 + 1) % n;
        const std::uint16_t* p =
            levels[std::size_t(level)].data() + std::size_t(slice) * std::size_t(n) * std::size_t(n);
        auto at = [&](int i, int j) { return float(p[std::size_t(j) * std::size_t(n) + std::size_t(i)]); };
        const float top = at(x0, y0) + (at(x1, y0) - at(x0, y0)) * tx;
        const float bottom = at(x0, y1) + (at(x1, y1) - at(x0, y1)) * tx;
        return (top + (bottom - top) * ty) * (1.0f / 65535.0f);
    };
    const float l = std::isfinite(lod) ? std::clamp(lod, 0.0f, float(levels.size() - 1)) : 0.0f;
    const int low = int(l);
    const float w = l - float(low);
    const float a = bilinear(low);
    return w > 0.0f ? a + (bilinear(low + 1) - a) * w : a;
}

TerrainReliefMaps load_terrain_relief_maps(const TerrainReliefLayers& layers, const ImportLimits& limits) {
    TerrainReliefMaps out;
    out.slices = layers.count;
    std::vector<GrayImage16> images(static_cast<std::size_t>(layers.count));
    int side = 0;
    for (int i = 0; i < layers.count; ++i) {
        const TerrainReliefLayer& l = layers.layer[std::size_t(i)];
        if (l.map.empty()) continue;
        auto problem = [&](const std::string& why) {
            out.problems.push_back(std::format("Terrain.layers[{}].displacementMap (/layers/{}/displacementMap): '{}' "
                                               "{}, so layer {} does not move the "
                                               "ground",
                                               i, i, l.map, why, i));
        };
        const std::string file = picture_file(l.map);
        const std::int64_t bytes = fs::exists(file) ? fs::file_size(file) : -1;
        if (bytes < 0) {
            problem("does not exist");
            continue;
        }
        if (auto fit = check_import_limit(limits, ImportLimit::FileBytes, std::uint64_t(bytes), l.map); !fit) {
            problem("is too large: " + fit.error().message);
            continue;
        }
        auto data = fs::read_bytes(file);
        if (!data) {
            problem("cannot be read (" + data.error().message + ")");
            continue;
        }
        auto img = decode_channel16(data->data(), data->size(), l.channel, limits, l.map);
        if (!img) {
            problem("is not a picture the engine reads (" + img.error().message + ")");
            continue;
        }
        if (img->empty()) {
            problem("is empty");
            continue;
        }
        side = std::max({side, img->width, img->height});
        images[std::size_t(i)] = std::move(*img);
        out.mask |= 1u << i;
    }
    if (out.mask == 0) return out;
    out.size = side_for(side);
    const std::size_t slice = std::size_t(out.size) * std::size_t(out.size);
    out.levels.emplace_back(slice * std::size_t(out.slices), std::uint16_t(32768));
    for (int i = 0; i < out.slices; ++i) {
        if (!((out.mask >> i) & 1u)) continue;
        const std::vector<std::uint16_t> one = resampled(images[std::size_t(i)], out.size);
        std::copy(one.begin(), one.end(), out.levels[0].begin() + std::ptrdiff_t(slice * std::size_t(i)));
    }
    for (int n = out.size / 2, level = 1; n >= 1; n /= 2, ++level) {
        const std::vector<std::uint16_t>& from = out.levels[std::size_t(level - 1)];
        std::vector<std::uint16_t> to(std::size_t(n) * std::size_t(n) * std::size_t(out.slices));
        const std::size_t fromSide = std::size_t(2 * n);
        for (std::size_t s = 0; s < std::size_t(out.slices); ++s)
            for (std::size_t y = 0; y < std::size_t(n); ++y)
                for (std::size_t x = 0; x < std::size_t(n); ++x) {
                    const std::size_t at = s * fromSide * fromSide + 2 * y * fromSide + 2 * x;
                    const std::uint32_t sum =
                        std::uint32_t(from[at]) + from[at + 1] + from[at + fromSide] + from[at + fromSide + 1];
                    to[s * std::size_t(n) * std::size_t(n) + y * std::size_t(n) + x] = std::uint16_t((sum + 2) / 4);
                }
        out.levels.push_back(std::move(to));
    }
    return out;
}

void terrain_blend_heights(float* w, const float* h, int n, float blend) {
    if (!(blend > 0.0f)) return;
    float e[kMaxTerrainLayers]{};
    float top = 0.0f;
    const int count = std::clamp(n, 0, int(kMaxTerrainLayers));
    for (int i = 0; i < count; ++i) {
        e[i] = w[i] * (1.0f + h[i]);
        top = std::max(top, e[i]);
    }
    top = std::max(top - kTerrainBlendDepth, 0.0f);
    float sum = 0.0f;
    for (int i = 0; i < count; ++i) {
        e[i] = std::max(e[i] - top, 0.0f);
        sum += e[i];
    }
    if (!(sum > 1.0e-6f)) return;
    const float t = std::min(blend, 1.0f);
    for (int i = 0; i < count; ++i) w[i] += (e[i] / sum - w[i]) * t;
}

float terrain_relief_height(const TerrainReliefMaps& maps, const TerrainReliefLayers& layers, const TerrainHeights& h,
                            float heightBlend, float u, float v, float localX, float localZ, float spacing) {
    if (maps.mask == 0) return 0.0f;
    const int n = layers.count;
    float w[kMaxTerrainLayers]{}, height[kMaxTerrainLayers]{};
    terrain_splat_weights(&h, n, u, v, w);
    float value[kMaxTerrainLayers]{};
    for (int i = 0; i < n; ++i) {
        height[i] = 0.5f;
        if (!((maps.mask >> i) & 1u) || !(w[i] > 0.0f)) continue;
        const TerrainReliefLayer& l = layers.layer[std::size_t(i)];
        const float texel = l.tileSize / float(maps.size);
        const float lod = spacing > texel ? det::log2(spacing / texel) : 0.0f;
        height[i] = maps.sample(i, localX / l.tileSize, localZ / l.tileSize, lod);
        value[i] = (height[i] - l.middle) * l.scale;
    }
    terrain_blend_heights(w, height, n, heightBlend);
    float sum = 0.0f;
    for (int i = 0; i < n; ++i) sum += w[i] * value[i];
    return sum;
}

}  // namespace fa
