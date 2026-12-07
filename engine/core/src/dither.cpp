// Dithering: ordered matrices, void-and-cluster blue noise, error-diffusion kernels and the CPU quantizer (fa/core/dither.h).
#include "fa/core/dither.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <format>

#include "fa/core/image.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

struct MethodName {
    DitherMethod method;
    const char* name;
};
constexpr MethodName kNames[] = {
    {DitherMethod::None, "none"},
    {DitherMethod::Bayer2, "bayer2"},
    {DitherMethod::Bayer4, "bayer4"},
    {DitherMethod::Bayer8, "bayer8"},
    {DitherMethod::Bayer16, "bayer16"},
    {DitherMethod::ClusteredDot, "clusteredDot"},
    {DitherMethod::BlueNoise, "blueNoise"},
    {DitherMethod::FloydSteinberg, "floydSteinberg"},
    {DitherMethod::Atkinson, "atkinson"},
    {DitherMethod::Sierra, "sierra"},
    {DitherMethod::SierraLite, "sierraLite"},
    {DitherMethod::Burkes, "burkes"},
    {DitherMethod::Jarvis, "jarvis"},
    {DitherMethod::Stucki, "stucki"},
};

// ---- ordered matrices ---------------------------------------------------------------------------------------------------

// The classic recursive Bayer matrix of side n (a power of two, 2..16), the same ranks as the image tools always used.
OrderedMatrix make_bayer(int n) {
    std::vector<int> m = {0, 2, 3, 1};
    for (int size = 2; size < n; size *= 2) {
        std::vector<int> next(std::size_t(size) * size * 4);
        const int s2 = size * 2;
        for (int y = 0; y < size; ++y)
            for (int x = 0; x < size; ++x) {
                const int v = m[std::size_t(y) * size + x] * 4;
                next[std::size_t(y) * s2 + x] = v;
                next[std::size_t(y) * s2 + x + size] = v + 2;
                next[std::size_t(y + size) * s2 + x] = v + 3;
                next[std::size_t(y + size) * s2 + x + size] = v + 1;
            }
        m = std::move(next);
    }
    OrderedMatrix out;
    out.size = n;
    out.values.assign(m.begin(), m.end());
    return out;
}

// A halftone screen at 45 degrees, 8 x 8: two dots per tile, at (0, 0) and (4, 4). A cell's rank is its place when the cells are
// sorted by distance (on the torus) to the nearest dot centre, then by row and column: the dots grow until they touch, then the
// gaps between them close.
OrderedMatrix make_clustered_dot() {
    constexpr int n = 8;
    struct Cell {
        int d2, x, y;
    };
    std::vector<Cell> cells;
    auto torus = [](int a, int b) {
        const int d = std::abs(a - b);
        return std::min(d, n - d);
    };
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const int a = torus(x, 0) * torus(x, 0) + torus(y, 0) * torus(y, 0);
            const int b = torus(x, 4) * torus(x, 4) + torus(y, 4) * torus(y, 4);
            cells.push_back({std::min(a, b), x, y});
        }
    std::sort(cells.begin(), cells.end(), [](const Cell& l, const Cell& r) {
        if (l.d2 != r.d2) return l.d2 < r.d2;
        if (l.y != r.y) return l.y < r.y;
        return l.x < r.x;
    });
    OrderedMatrix out;
    out.size = n;
    out.values.assign(std::size_t(n) * n, 0);
    for (std::size_t rank = 0; rank < cells.size(); ++rank)
        out.values[std::size_t(cells[rank].y) * n + std::size_t(cells[rank].x)] = std::uint16_t(rank);
    return out;
}

// ---- blue noise ---------------------------------------------------------------------------------------------------------

// splitmix64: an integer-only generator, the same numbers everywhere.
struct SplitMix {
    std::uint64_t state;
    std::uint64_t next() {
        std::uint64_t z = (state += 0x9E3779B97F4A7C15ull);
        z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
        z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
        return z ^ (z >> 31);
    }
};

constexpr int kRadius = 5;  // the Gaussian (sigma 1.5) is cut where it is below 2e-5
constexpr int kKernelSide = 2 * kRadius + 1;

// exp(-d2 / 4.5) (a Gaussian with sigma 1.5) in Q30 fixed point, by integer maths only: exp(-u) for u = d2 / 288 as a Taylor series,
// squared six times.
std::int64_t gauss_q30(int d2) {
    const std::int64_t one = std::int64_t(1) << 30;
    const std::int64_t u = (std::int64_t(2 * d2) << 30) / (9 * 64);
    const std::int64_t u2 = (u * u) >> 30, u3 = (u2 * u) >> 30, u4 = (u3 * u) >> 30;
    std::int64_t x = one - u + u2 / 2 - u3 / 6 + u4 / 24;
    for (int i = 0; i < 6; ++i) x = (x * x) >> 30;
    return x;
}

// A binary pattern on a torus and the Gaussian-filtered density of its ones around every cell.
class VoidCluster {
public:
    explicit VoidCluster(int n) : n_(n), bit_(std::size_t(n) * n, 0), energy_(std::size_t(n) * n, 0) {
        for (int dy = -kRadius; dy <= kRadius; ++dy)
            for (int dx = -kRadius; dx <= kRadius; ++dx)
                kernel_[std::size_t(dy + kRadius) * kKernelSide + std::size_t(dx + kRadius)] =
                    gauss_q30(dx * dx + dy * dy);
    }

    void set(int p, bool on) {
        if ((bit_[std::size_t(p)] != 0) == on) return;
        bit_[std::size_t(p)] = on ? 1 : 0;
        const int px = p % n_, py = p / n_;
        const std::int64_t sign = on ? 1 : -1;
        for (int dy = -kRadius; dy <= kRadius; ++dy) {
            const int row = ((py + dy) % n_ + n_) % n_ * n_;
            for (int dx = -kRadius; dx <= kRadius; ++dx) {
                const int q = row + ((px + dx) % n_ + n_) % n_;
                energy_[std::size_t(q)] +=
                    sign * kernel_[std::size_t(dy + kRadius) * kKernelSide + std::size_t(dx + kRadius)];
            }
        }
    }
    bool on(int p) const { return bit_[std::size_t(p)] != 0; }

    // The one with the most ones around it (first in reading order on a tie); -1 when there is none.
    int tightest_cluster() const {
        int best = -1;
        std::int64_t bestE = 0;
        for (std::size_t i = 0; i < bit_.size(); ++i)
            if (bit_[i] != 0 && (best < 0 || energy_[i] > bestE)) best = int(i), bestE = energy_[i];
        return best;
    }
    // The zero with the fewest ones around it (first on a tie); -1 when there is none.
    int largest_void() const {
        int best = -1;
        std::int64_t bestE = 0;
        for (std::size_t i = 0; i < bit_.size(); ++i)
            if (bit_[i] == 0 && (best < 0 || energy_[i] < bestE)) best = int(i), bestE = energy_[i];
        return best;
    }

private:
    int n_;
    std::vector<std::uint8_t> bit_;
    std::vector<std::int64_t> energy_;
    std::array<std::int64_t, kKernelSide * kKernelSide> kernel_{};
};

const DiffusionTap kFloydSteinberg[] = {{1, 0, 7}, {-1, 1, 3}, {0, 1, 5}, {1, 1, 1}};
const DiffusionTap kAtkinson[] = {{1, 0, 1}, {2, 0, 1}, {-1, 1, 1}, {0, 1, 1}, {1, 1, 1}, {0, 2, 1}};
const DiffusionTap kSierra[] = {{1, 0, 5}, {2, 0, 3}, {-2, 1, 2}, {-1, 1, 4}, {0, 1, 5},
                                {1, 1, 4}, {2, 1, 2}, {-1, 2, 2}, {0, 2, 3},  {1, 2, 2}};
const DiffusionTap kSierraLite[] = {{1, 0, 2}, {-1, 1, 1}, {0, 1, 1}};
const DiffusionTap kBurkes[] = {{1, 0, 8}, {2, 0, 4}, {-2, 1, 2}, {-1, 1, 4}, {0, 1, 8}, {1, 1, 4}, {2, 1, 2}};
const DiffusionTap kJarvis[] = {{1, 0, 7}, {2, 0, 5},  {-2, 1, 3}, {-1, 1, 5}, {0, 1, 7}, {1, 1, 5},
                                {2, 1, 3}, {-2, 2, 1}, {-1, 2, 3}, {0, 2, 5},  {1, 2, 3}, {2, 2, 1}};
const DiffusionTap kStucki[] = {{1, 0, 8}, {2, 0, 4},  {-2, 1, 2}, {-1, 1, 4}, {0, 1, 8}, {1, 1, 4},
                                {2, 1, 2}, {-2, 2, 1}, {-1, 2, 2}, {0, 2, 4},  {1, 2, 2}, {2, 2, 1}};

const DiffusionKernel kNoKernel{{}, 1};
const DiffusionKernel kKernelFs{kFloydSteinberg, 16};
const DiffusionKernel kKernelAtkinson{kAtkinson, 8};
const DiffusionKernel kKernelSierra{kSierra, 32};
const DiffusionKernel kKernelSierraLite{kSierraLite, 4};
const DiffusionKernel kKernelBurkes{kBurkes, 32};
const DiffusionKernel kKernelJarvis{kJarvis, 48};
const DiffusionKernel kKernelStucki{kStucki, 42};

}  // namespace

// ---- names ----------------------------------------------------------------------------------------------------------------

const char* dither_method_name(DitherMethod method) {
    for (const MethodName& n : kNames)
        if (n.method == method) return n.name;
    return "none";
}

const std::vector<std::string>& dither_method_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> out;
        for (const MethodName& n : kNames) out.push_back(n.name);
        return out;
    }();
    return names;
}

Result<DitherMethod> parse_dither_method(std::string_view name) {
    for (const MethodName& n : kNames)
        if (name == n.name) return n.method;
    return make_error(did_you_mean("dither method '" + std::string(name) + "'", dither_method_names()),
                      "Ordered methods (bayer2 .. bayer16, clusteredDot, blueNoise) work everywhere; error diffusion "
                      "(floydSteinberg .. stucki) only on pictures.");
}

bool is_ordered(DitherMethod method) {
    return method == DitherMethod::Bayer2 || method == DitherMethod::Bayer4 || method == DitherMethod::Bayer8 ||
           method == DitherMethod::Bayer16 || method == DitherMethod::ClusteredDot || method == DitherMethod::BlueNoise;
}

bool is_error_diffusion(DitherMethod method) { return !diffusion_kernel(method).taps.empty(); }

// ---- ordered ----------------------------------------------------------------------------------------------------------------

float OrderedMatrix::threshold(int x, int y) const {
    if (size <= 0) return 0.5f;
    const int mx = (x % size + size) % size, my = (y % size + size) % size;
    return (float(values[std::size_t(my) * std::size_t(size) + std::size_t(mx)]) + 0.5f) / float(size * size);
}

Result<OrderedMatrix> blue_noise(int size, std::uint32_t seed) {
    if (size < kMinBlueNoiseSize || size > kMaxBlueNoiseSize)
        return make_error(
            std::format("blue noise size {} is outside {} .. {}", size, kMinBlueNoiseSize, kMaxBlueNoiseSize),
            "Use 64 (the default) or another size from 16 to 128; the texture tiles, so a small one repeats more "
            "visibly.");
    const int cells = size * size;
    VoidCluster pattern(size);
    // The start: about 10% of the cells, picked by the generator.
    const int ones = std::max(1, cells / 10);
    SplitMix rng{(std::uint64_t(seed) << 32) | seed};
    for (int placed = 0; placed < ones;) {
        const int p = int(rng.next() % std::uint64_t(cells));
        if (pattern.on(p)) continue;
        pattern.set(p, true);
        ++placed;
    }
    // Make the pattern even: move the tightest one into the largest void until it would go back where it was.
    for (int step = 0; step < cells * 8; ++step) {
        const int cluster = pattern.tightest_cluster();
        pattern.set(cluster, false);
        const int hole = pattern.largest_void();
        pattern.set(hole, true);
        if (hole == cluster) break;
    }
    OrderedMatrix out;
    out.size = size;
    out.values.assign(std::size_t(cells), 0);
    // The ones get ranks ones-1 .. 0 by taking the tightest cluster away one at a time.
    VoidCluster removing = pattern;
    for (int rank = ones - 1; rank >= 0; --rank) {
        const int cluster = removing.tightest_cluster();
        out.values[std::size_t(cluster)] = std::uint16_t(rank);
        removing.set(cluster, false);
    }
    // The rest get ranks ones .. cells-1 by filling the largest void one at a time (past half full, the largest void is the same
    // cell as the tightest cluster of zeros).
    for (int rank = ones; rank < cells; ++rank) {
        const int hole = pattern.largest_void();
        out.values[std::size_t(hole)] = std::uint16_t(rank);
        pattern.set(hole, true);
    }
    return out;
}

const OrderedMatrix& ordered_matrix(DitherMethod method) {
    static const OrderedMatrix none;
    static const OrderedMatrix bayer2 = make_bayer(2), bayer4 = make_bayer(4), bayer8 = make_bayer(8),
                               bayer16 = make_bayer(16);
    static const OrderedMatrix clustered = make_clustered_dot();
    switch (method) {
        case DitherMethod::Bayer2: return bayer2;
        case DitherMethod::Bayer4: return bayer4;
        case DitherMethod::Bayer8: return bayer8;
        case DitherMethod::Bayer16: return bayer16;
        case DitherMethod::ClusteredDot: return clustered;
        case DitherMethod::BlueNoise: {
            static const OrderedMatrix blue = [] {
                auto r = blue_noise();
                FA_ASSERT(r.ok(), "the default blue noise size is valid");
                return std::move(r.value());
            }();
            return blue;
        }
        default: return none;
    }
}

const DiffusionKernel& diffusion_kernel(DitherMethod method) {
    switch (method) {
        case DitherMethod::FloydSteinberg: return kKernelFs;
        case DitherMethod::Atkinson: return kKernelAtkinson;
        case DitherMethod::Sierra: return kKernelSierra;
        case DitherMethod::SierraLite: return kKernelSierraLite;
        case DitherMethod::Burkes: return kKernelBurkes;
        case DitherMethod::Jarvis: return kKernelJarvis;
        case DitherMethod::Stucki: return kKernelStucki;
        default: return kNoKernel;
    }
}

// ---- quantize ---------------------------------------------------------------------------------------------------------------

float dither_spread(std::size_t colors) {
    return std::min(1.0f, 1.26f / std::cbrt(float(std::max<std::size_t>(colors, 1))));
}

void quantize_plane(std::span<float> rgba, int width, int height, const Palette& palette, const QuantizeParams& params,
                    std::span<std::int16_t> indices) {
    if (palette.empty() || width < 1 || height < 1) return;
    const std::size_t count = std::size_t(width) * std::size_t(height);
    if (rgba.size() < count * 4) return;
    const bool wantIndices = indices.size() >= count;
    if (wantIndices) std::fill(indices.begin(), indices.begin() + std::ptrdiff_t(count), std::int16_t(-1));
    const PaletteMatcher matcher(palette);
    const float strength = params.strength;
    const float spread = params.spread > 0.0f ? params.spread : dither_spread(palette.size());
    auto put = [&](std::size_t pixel, int index) {
        float* p = &rgba[pixel * 4];
        for (std::size_t c = 0; c < 3; ++c) p[c] = matcher.rgb(std::size_t(index))[c];
        if (wantIndices) indices[pixel] = std::int16_t(index);
    };

    if (params.method == DitherMethod::None) {
        for (std::size_t i = 0; i < count; ++i)
            if (rgba[i * 4 + 3] > 0) put(i, matcher.nearest(&rgba[i * 4]));
    } else if (is_ordered(params.method)) {
        const OrderedMatrix& m = ordered_matrix(params.method);
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x) {
                const std::size_t i = std::size_t(y) * std::size_t(width) + std::size_t(x);
                const float* p = &rgba[i * 4];
                if (!(p[3] > 0)) continue;  // NaN alpha too, as in the None branch
                const float t = m.threshold(x + params.originX, y + params.originY) - 0.5f;
                float in[3];
                for (std::size_t c = 0; c < 3; ++c) in[c] = p[c] + t * spread * strength;
                put(i, matcher.nearest(in));
            }
    } else if (is_error_diffusion(params.method)) {
        const DiffusionKernel& kernel = diffusion_kernel(params.method);
        std::vector<float> weights;
        for (const DiffusionTap& t : kernel.taps) weights.push_back(float(t.weight) / float(kernel.divisor));
        std::vector<float> buf(rgba.begin(), rgba.begin() + std::ptrdiff_t(count * 4));
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x) {
                const std::size_t i = std::size_t(y) * std::size_t(width) + std::size_t(x);
                if (!(rgba[i * 4 + 3] > 0)) continue;  // NaN alpha too, as in the None branch
                float* p = &buf[i * 4];
                const int index = matcher.nearest(p);
                const auto& out = matcher.rgb(std::size_t(index));
                for (std::size_t c = 0; c < 3; ++c) {
                    const float err = (p[c] - out[c]) * strength;
                    for (std::size_t k = 0; k < kernel.taps.size(); ++k) {
                        const int nx = x + kernel.taps[k].dx, ny = y + kernel.taps[k].dy;
                        if (nx < 0 || ny < 0 || nx >= width || ny >= height) continue;
                        const std::size_t ni = std::size_t(ny) * std::size_t(width) + std::size_t(nx);
                        if (rgba[ni * 4 + 3] <= 0) continue;
                        buf[ni * 4 + c] += err * weights[k];
                    }
                    p[c] = out[c];
                }
                if (wantIndices) indices[i] = std::int16_t(index);
            }
        for (std::size_t i = 0; i < count; ++i)
            if (rgba[i * 4 + 3] > 0)
                for (std::size_t c = 0; c < 3; ++c) rgba[i * 4 + c] = buf[i * 4 + c];
    }
}

namespace {

Result<std::vector<std::int16_t>> quantize_to_indices(const Image& image, const Palette& palette, DitherMethod method,
                                                      float strength) {
    if (palette.empty())
        return make_error("Cannot quantize to an empty palette",
                          "Give the palette at least one colour (a built-in one such as \"1bit\", or a file).");
    if (image.empty()) return std::vector<std::int16_t>();
    const std::uint64_t pixels = std::uint64_t(image.width) * std::uint64_t(image.height);
    if (pixels > kMaxQuantizePixels)
        return make_error(
            std::format("Cannot quantize a {} x {} picture: {} pixels is more than the {} the quantizer takes",
                        image.width, image.height, pixels, kMaxQuantizePixels),
            "Quantize it in tiles (QuantizeParams::originX/originY keep an ordered pattern aligned) or shrink it "
            "first.");
    if (std::uint64_t(image.rgba.size()) < pixels * 4)
        return make_error(std::format("The {} x {} picture holds {} bytes of pixels, fewer than the {} it needs",
                                      image.width, image.height, image.rgba.size(), pixels * 4),
                          "Fill Image::rgba with width * height * 4 bytes (RGBA8).");
    std::vector<float> plane(std::size_t(pixels) * 4);
    for (std::size_t i = 0; i < plane.size(); ++i) plane[i] = image.rgba[i] / 255.0f;
    std::vector<std::int16_t> indices(std::size_t(pixels), -1);
    QuantizeParams params;
    params.method = method;
    params.strength = strength;
    quantize_plane(plane, image.width, image.height, palette, params, indices);
    return indices;
}

}  // namespace

Result<std::vector<std::int16_t>> quantize_indices(const Image& image, const Palette& palette, DitherMethod method,
                                                   float strength) {
    return quantize_to_indices(image, palette, method, strength);
}

Result<void> quantize(Image& image, const Palette& palette, DitherMethod method, float strength) {
    auto indices = quantize_to_indices(image, palette, method, strength);
    if (!indices) return indices.error();
    for (std::size_t i = 0; i < indices->size(); ++i) {
        const std::int16_t index = (*indices)[i];
        if (index < 0) continue;
        const PaletteColor& c = palette.colors[std::size_t(index)];
        image.rgba[i * 4 + 0] = c.r;
        image.rgba[i * 4 + 1] = c.g;
        image.rgba[i * 4 + 2] = c.b;
    }
    return {};
}

}  // namespace fa
