// Dithering (fa/core/dither.h): names, the ordered matrices, the blue-noise texture, the diffusion kernels and quantize (checked
// against a copy of the image tools' own loops, which the tools must keep reproducing).
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/dither.h"
#include "fa/core/image.h"
#include "fa/core/palette.h"

using namespace fa;

namespace {

bool is_permutation(const OrderedMatrix& m) {
    std::vector<int> seen(m.values.size(), 0);
    for (std::uint16_t v : m.values) {
        if (v >= seen.size()) return false;
        ++seen[v];
    }
    return std::all_of(seen.begin(), seen.end(), [](int n) { return n == 1; });
}

std::uint64_t fnv1a(const std::vector<std::uint16_t>& values) {
    std::uint64_t h = 1469598103934665603ull;
    for (std::uint16_t v : values) {
        h = (h ^ (v & 0xFF)) * 1099511628211ull;
        h = (h ^ (v >> 8)) * 1099511628211ull;
    }
    return h;
}

// The variance of the mean of every `block` x `block` tile (on a torus) of a texture's normalised thresholds: the energy it keeps at
// low frequencies. Blue noise keeps little of it, white noise a lot.
double block_mean_variance(const OrderedMatrix& m, int block) {
    std::vector<double> means;
    for (int by = 0; by < m.size; by += block)
        for (int bx = 0; bx < m.size; bx += block) {
            double sum = 0;
            for (int y = 0; y < block; ++y)
                for (int x = 0; x < block; ++x) sum += m.threshold(bx + x, by + y);
            means.push_back(sum / (block * block));
        }
    double mean = 0;
    for (double v : means) mean += v;
    mean /= double(means.size());
    double var = 0;
    for (double v : means) var += (v - mean) * (v - mean);
    return var / double(means.size());
}

// ---- a copy of the image tools' quantize loops (tools/common/src/image_doc_ops.cpp, Quantizer and apply_quantize) ----------------

struct RefQuantizer {
    std::vector<std::array<float, 3>> rgb, lab;
    float spread = 1.0f;
    void nearest(const float* in, float* out) const {
        const auto p = oklab_from_srgb(in);
        std::size_t best = 0;
        float bestD = 1e30f;
        for (std::size_t i = 0; i < lab.size(); ++i) {
            const float dl = p[0] - lab[i][0], da = p[1] - lab[i][1], db = p[2] - lab[i][2],
                        dd = dl * dl + da * da + db * db;
            if (dd < bestD) bestD = dd, best = i;
        }
        for (int c = 0; c < 3; ++c) out[c] = rgb[best][std::size_t(c)];
    }
};

std::vector<int> ref_bayer(int n) {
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
    return m;
}

std::vector<float> ref_quantize(std::vector<float> px, int w, int h, const Palette& palette, const std::string& method,
                                float strength, int ox, int oy) {
    RefQuantizer q;
    for (const PaletteColor& c : palette.colors) {
        q.rgb.push_back({c.r / 255.0f, c.g / 255.0f, c.b / 255.0f});
        q.lab.push_back(oklab_from_srgb(q.rgb.back().data()));
    }
    q.spread = std::min(1.0f, 1.26f / std::cbrt(float(q.rgb.size())));
    const std::size_t count = std::size_t(w) * h;
    auto at = [&](int x, int y) { return &px[(std::size_t(y) * w + x) * 4]; };
    if (method == "none") {
        for (std::size_t i = 0; i < count; ++i) {
            float* p = &px[i * 4];
            if (p[3] > 0) q.nearest(p, p);
        }
    } else if (method.rfind("bayer", 0) == 0) {
        const int n = method == "bayer2" ? 2 : method == "bayer4" ? 4 : 8;
        const std::vector<int> m = ref_bayer(n);
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                float* p = at(x, y);
                if (p[3] <= 0) continue;
                const int mx = ((x + ox) % n + n) % n, my = ((y + oy) % n + n) % n;
                const float t = (float(m[std::size_t(my) * n + mx]) + 0.5f) / float(n * n) - 0.5f;
                float in[3];
                for (int c = 0; c < 3; ++c) in[c] = p[c] + t * q.spread * strength;
                q.nearest(in, p);
            }
    } else {
        struct Tap {
            int dx, dy;
            float w;
        };
        static const std::vector<Tap> fs = {
            {1, 0, 7 / 16.0f}, {-1, 1, 3 / 16.0f}, {0, 1, 5 / 16.0f}, {1, 1, 1 / 16.0f}};
        static const std::vector<Tap> atkinson = {{1, 0, 1 / 8.0f}, {2, 0, 1 / 8.0f}, {-1, 1, 1 / 8.0f},
                                                  {0, 1, 1 / 8.0f}, {1, 1, 1 / 8.0f}, {0, 2, 1 / 8.0f}};
        const auto& taps = method == "atkinson" ? atkinson : fs;
        std::vector<float> buf = px;
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                float* p = &buf[(std::size_t(y) * w + x) * 4];
                if (at(x, y)[3] <= 0) continue;
                float out[3];
                q.nearest(p, out);
                for (int c = 0; c < 3; ++c) {
                    const float err = (p[c] - out[c]) * strength;
                    for (const Tap& t : taps) {
                        const int nx = x + t.dx, ny = y + t.dy;
                        if (nx < 0 || ny < 0 || nx >= w || ny >= h || at(nx, ny)[3] <= 0) continue;
                        buf[(std::size_t(ny) * w + nx) * 4 + std::size_t(c)] += err * t.w;
                    }
                    p[c] = out[c];
                }
            }
        for (std::size_t i = 0; i < count; ++i)
            if (px[i * 4 + 3] > 0)
                for (int c = 0; c < 3; ++c) px[i * 4 + std::size_t(c)] = buf[i * 4 + std::size_t(c)];
    }
    return px;
}

// A colour ramp with a hole of transparent pixels, deterministic.
std::vector<float> test_plane(int w, int h) {
    std::vector<float> px(std::size_t(w) * h * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            float* p = &px[(std::size_t(y) * w + x) * 4];
            p[0] = float(x) / float(w - 1);
            p[1] = float(y) / float(h - 1);
            p[2] = float((x * 7 + y * 3) % 17) / 16.0f;
            p[3] = (x > w / 3 && x < w / 2 && y > h / 3 && y < h / 2) ? 0.0f : 1.0f;
        }
    return px;
}

}  // namespace

TEST_CASE("dither method names round-trip and a wrong one is taught") {
    const auto& names = dither_method_names();
    CHECK(names == std::vector<std::string>{"none", "bayer2", "bayer4", "bayer8", "bayer16", "clusteredDot",
                                            "blueNoise", "floydSteinberg", "atkinson", "sierra", "sierraLite", "burkes",
                                            "jarvis", "stucki"});
    for (std::size_t i = 0; i < names.size(); ++i) {
        auto m = parse_dither_method(names[i]);
        REQUIRE(m.ok());
        CHECK(std::string(dither_method_name(*m)) == names[i]);
        CHECK(int(*m) == int(i));
    }
    auto bad = parse_dither_method("bayer3");
    REQUIRE(!bad.ok());
    CHECK(bad.error().message.find("bayer4") != std::string::npos);  // did you mean
    CHECK(!bad.error().hint.empty());
    CHECK(!parse_dither_method("Bayer4").ok());
}

TEST_CASE("is_ordered and is_error_diffusion split the methods") {
    int ordered = 0, diffusion = 0, neither = 0;
    for (int i = 0; i <= int(DitherMethod::Stucki); ++i) {
        const auto m = DitherMethod(i);
        CHECK(!(is_ordered(m) && is_error_diffusion(m)));
        (is_ordered(m) ? ordered : is_error_diffusion(m) ? diffusion : neither)++;
    }
    CHECK(ordered == 6);
    CHECK(diffusion == 7);
    CHECK(neither == 1);
    CHECK(is_ordered(DitherMethod::BlueNoise));
    CHECK(is_error_diffusion(DitherMethod::Atkinson));
    CHECK(!is_ordered(DitherMethod::None));
    CHECK(ordered_matrix(DitherMethod::None).size == 0);
    CHECK(ordered_matrix(DitherMethod::Jarvis).size == 0);
}

TEST_CASE("ordered matrices: sizes, ranks and thresholds") {
    const std::pair<DitherMethod, int> sizes[] = {
        {DitherMethod::Bayer2, 2},   {DitherMethod::Bayer4, 4},       {DitherMethod::Bayer8, 8},
        {DitherMethod::Bayer16, 16}, {DitherMethod::ClusteredDot, 8}, {DitherMethod::BlueNoise, kDefaultBlueNoiseSize}};
    for (const auto& [method, size] : sizes) {
        CAPTURE(dither_method_name(method));
        const OrderedMatrix& m = ordered_matrix(method);
        CHECK(m.size == size);
        CHECK(m.values.size() == std::size_t(size) * size);
        CHECK(is_permutation(m));
        for (int y = -3; y < size + 3; ++y)
            for (int x = -3; x < size + 3; ++x) {
                const float t = m.threshold(x, y);
                CHECK(t > 0.0f);
                CHECK(t < 1.0f);
                CHECK(t == m.threshold(x + size, y - size));  // the tile repeats, negative positions too
            }
    }
    // The values the image tools always used.
    CHECK(ordered_matrix(DitherMethod::Bayer2).values == std::vector<std::uint16_t>{0, 2, 3, 1});
    const auto& b4 = ordered_matrix(DitherMethod::Bayer4).values;
    CHECK(std::vector<std::uint16_t>(b4.begin(), b4.begin() + 8) ==
          std::vector<std::uint16_t>{0, 8, 2, 10, 12, 4, 14, 6});
    for (int n : {2, 4, 8}) {
        const auto ref = ref_bayer(n);
        const auto& m = ordered_matrix(DitherMethod(int(DitherMethod::Bayer2) + (n == 4 ? 1 : n == 8 ? 2 : 0))).values;
        REQUIRE(m.size() == ref.size());
        for (std::size_t i = 0; i < ref.size(); ++i) CHECK(int(m[i]) == ref[i]);
    }
    CHECK(ordered_matrix(DitherMethod::Bayer2).threshold(0, 0) == doctest::Approx(0.125f));
    // Clustered dot: dots at (0, 0) and (4, 4) grow first, the gaps between them close last.
    const OrderedMatrix& dot = ordered_matrix(DitherMethod::ClusteredDot);
    CHECK(dot.values[0] == 0);
    CHECK(dot.values[4 * 8 + 4] == 1);
    CHECK(dot.values[0 * 8 + 4] == 62);
    CHECK(dot.values[4 * 8 + 0] == 63);
    CHECK(dot.values[1] <
          dot.values[2 * 8 + 2]);  // a neighbour of the dot before a cell two steps away on the diagonal
}

TEST_CASE("blue noise: errors, determinism, a pinned hash, and quiet low frequencies") {
    CHECK(!blue_noise(15).ok());
    CHECK(!blue_noise(129).ok());
    CHECK(!blue_noise(0).ok());
    auto bad = blue_noise(8);
    CHECK(bad.error().message.find("16") != std::string::npos);
    CHECK(!bad.error().hint.empty());

    auto a = blue_noise();
    auto b = blue_noise(64, kDefaultBlueNoiseSeed);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a->size == 64);
    CHECK(a->values == b->values);
    CHECK(is_permutation(*a));
    CHECK(a->values == ordered_matrix(DitherMethod::BlueNoise).values);
    // Pinned: integer maths only, so every platform and compiler gives these bytes. A deliberate change of the algorithm changes it.
    CHECK(fnv1a(a->values) == 0xb073ce46ac181d3bull);
    auto other = blue_noise(64, 7);
    REQUIRE(other.ok());
    CHECK(other->values != a->values);
    CHECK(is_permutation(*other));
    auto small = blue_noise(kMinBlueNoiseSize);
    REQUIRE(small.ok());
    CHECK(is_permutation(*small));

    // A shuffle of the same ranks (white noise: no structure) keeps far more energy at low frequencies than the blue noise does.
    OrderedMatrix white = *a;
    std::uint64_t state = 12345;
    for (std::size_t i = white.values.size() - 1; i > 0; --i) {
        state = state * 6364136223846793005ull + 1442695040888963407ull;
        std::swap(white.values[i], white.values[std::size_t((state >> 33) % (i + 1))]);
    }
    const double blue8 = block_mean_variance(*a, 8), white8 = block_mean_variance(white, 8);
    CHECK(blue8 < white8 * 0.1);
    CHECK(block_mean_variance(*a, 4) < block_mean_variance(white, 4) * 0.2);
    // Neighbouring cells are far apart in rank on average (white noise: a third of the range).
    double neighbourSum = 0;
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) neighbourSum += std::abs(a->threshold(x, y) - a->threshold(x + 1, y));
    CHECK(neighbourSum / 4096.0 > 0.3);
}

TEST_CASE(
    "error-diffusion kernels: weights sum to the divisor (Atkinson keeps 6/8) and only reach pixels not yet visited") {
    for (int i = 0; i <= int(DitherMethod::Stucki); ++i) {
        const auto m = DitherMethod(i);
        const DiffusionKernel& k = diffusion_kernel(m);
        CAPTURE(dither_method_name(m));
        if (!is_error_diffusion(m)) {
            CHECK(k.taps.empty());
            continue;
        }
        int sum = 0;
        for (const DiffusionTap& t : k.taps) {
            sum += t.weight;
            CHECK(t.weight > 0);
            CHECK((t.dy > 0 || (t.dy == 0 && t.dx > 0)));
        }
        CHECK(sum == (m == DitherMethod::Atkinson ? 6 : k.divisor));
    }
    CHECK(diffusion_kernel(DitherMethod::FloydSteinberg).divisor == 16);
    CHECK(diffusion_kernel(DitherMethod::Atkinson).divisor == 8);
    CHECK(diffusion_kernel(DitherMethod::Sierra).divisor == 32);
    CHECK(diffusion_kernel(DitherMethod::SierraLite).divisor == 4);
    CHECK(diffusion_kernel(DitherMethod::Burkes).divisor == 32);
    CHECK(diffusion_kernel(DitherMethod::Jarvis).divisor == 48);
    CHECK(diffusion_kernel(DitherMethod::Stucki).divisor == 42);
    CHECK(diffusion_kernel(DitherMethod::Jarvis).taps.size() == 12);
}

TEST_CASE("quantize_plane matches the image tools' loops bit for bit") {
    const Palette palettes[] = {*builtin_palette("1bit"), *builtin_palette("pc16"), *builtin_palette("handheld4")};
    const int w = 37, h = 29;
    const auto src = test_plane(w, h);
    for (const Palette& palette : palettes)
        for (const char* method : {"none", "bayer2", "bayer4", "bayer8", "floydSteinberg", "atkinson"}) {
            for (float strength : {1.0f, 0.5f}) {
                CAPTURE(palette.name);
                CAPTURE(method);
                CAPTURE(strength);
                QuantizeParams params;
                params.method = *parse_dither_method(method);
                params.strength = strength;
                params.originX = 5;
                params.originY = -3;
                auto got = src;
                std::vector<std::int16_t> indices(std::size_t(w) * h, 7);
                quantize_plane(got, w, h, palette, params, indices);
                const auto want = ref_quantize(src, w, h, palette, method, strength, 5, -3);
                REQUIRE(got.size() == want.size());
                bool same = true;
                for (std::size_t i = 0; i < got.size() && same; ++i) same = got[i] == want[i];
                CHECK(same);
                // The indices name the entry each opaque pixel became; a transparent one is -1.
                bool indicesOk = true;
                for (std::size_t i = 0; i < std::size_t(w) * h; ++i) {
                    if (src[i * 4 + 3] <= 0) {
                        indicesOk = indicesOk && indices[i] == -1;
                        continue;
                    }
                    const PaletteColor& c = palette.colors[std::size_t(indices[i])];
                    indicesOk = indicesOk && got[i * 4] == c.r / 255.0f && got[i * 4 + 1] == c.g / 255.0f &&
                                got[i * 4 + 2] == c.b / 255.0f;
                }
                CHECK(indicesOk);
            }
        }
}

TEST_CASE("quantize_plane: every method keeps the palette and leaves transparent pixels alone") {
    const Palette& palette = *builtin_palette("grey4");
    const int w = 40, h = 24;
    const auto src = test_plane(w, h);
    for (int i = 0; i <= int(DitherMethod::Stucki); ++i) {
        const auto method = DitherMethod(i);
        CAPTURE(dither_method_name(method));
        QuantizeParams params;
        params.method = method;
        auto got = src;
        quantize_plane(got, w, h, palette, params);
        bool ok = true;
        for (std::size_t p = 0; p < std::size_t(w) * h; ++p) {
            if (src[p * 4 + 3] <= 0) {
                for (std::size_t c = 0; c < 4; ++c) ok = ok && got[p * 4 + c] == src[p * 4 + c];
                continue;
            }
            ok = ok && got[p * 4 + 3] == src[p * 4 + 3];
            bool inPalette = false;
            for (const PaletteColor& c : palette.colors)
                inPalette = inPalette || (got[p * 4] == c.r / 255.0f && got[p * 4 + 1] == c.g / 255.0f &&
                                          got[p * 4 + 2] == c.b / 255.0f);
            ok = ok && inPalette;
        }
        CHECK(ok);
    }
    // Nothing happens for an empty palette or a plane that is too small.
    auto untouched = src;
    quantize_plane(untouched, w, h, Palette{}, QuantizeParams{});
    CHECK(untouched == src);
    quantize_plane(untouched, w + 1, h, *builtin_palette("1bit"), QuantizeParams{});
    CHECK(untouched == src);
}

TEST_CASE("quantize_plane: a NaN pixel or a huge strength keeps every index inside the palette") {
    const Palette& palette = *builtin_palette("grey4");
    const int w = 24, h = 16;
    const float nan = std::numeric_limits<float>::quiet_NaN();
    for (int i = 0; i <= int(DitherMethod::Stucki); ++i) {
        const auto method = DitherMethod(i);
        CAPTURE(dither_method_name(method));
        for (const float strength : {1.0f, 1e30f, 3e38f}) {
            CAPTURE(strength);
            auto plane = test_plane(w, h);
            plane[(5 * w + 7) * 4] = nan;  // a NaN channel; with a huge strength the error grows to inf and then NaN
            plane[(9 * w + 3) * 4 + 1] = nan;
            QuantizeParams params;
            params.method = method;
            params.strength = strength;
            std::vector<std::int16_t> indices(std::size_t(w) * h, std::int16_t(-2));
            quantize_plane(plane, w, h, palette, params, indices);
            bool inside = true, written = true;
            for (std::size_t p = 0; p < indices.size(); ++p) {
                if (plane[p * 4 + 3] <= 0) continue;  // transparent pixels get no index
                inside = inside && indices[p] >= 0 && std::size_t(indices[p]) < palette.size();
                if (inside) written = written && plane[p * 4] == palette.colors[std::size_t(indices[p])].r / 255.0f;
            }
            CHECK(inside);
            CHECK(written);
        }
    }
}

TEST_CASE("quantize_plane: a pixel whose alpha is NaN is left alone by every method, like a transparent one") {
    const Palette& palette = *builtin_palette("grey4");
    const int w = 8, h = 8;
    const float nan = std::numeric_limits<float>::quiet_NaN();
    for (int i = 0; i <= int(DitherMethod::Stucki); ++i) {
        const auto method = DitherMethod(i);
        CAPTURE(dither_method_name(method));
        auto plane = test_plane(w, h);
        const std::size_t p = std::size_t(3 * w + 4);
        plane[p * 4 + 3] = nan;
        const float r = plane[p * 4], g = plane[p * 4 + 1], b = plane[p * 4 + 2];
        QuantizeParams params;
        params.method = method;
        std::vector<std::int16_t> indices(std::size_t(w) * h, std::int16_t(-2));
        quantize_plane(plane, w, h, palette, params, indices);
        CHECK(indices[p] == -1);
        CHECK(plane[p * 4] == r);
        CHECK(plane[p * 4 + 1] == g);
        CHECK(plane[p * 4 + 2] == b);
    }
}

TEST_CASE(
    "quantize: a grey gradient to 1 bit gets whiter from left to right with every method, and each method differs") {
    const int w = 128, h = 16;
    Image ramp;
    ramp.width = w;
    ramp.height = h;
    ramp.rgba.resize(std::size_t(w) * h * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint8_t* p = &ramp.rgba[(std::size_t(y) * w + x) * 4];
            p[0] = p[1] = p[2] = std::uint8_t(x * 255 / (w - 1));
            p[3] = 255;
        }
    const Palette& bit = *builtin_palette("1bit");
    std::vector<std::vector<std::uint8_t>> results;
    for (int i = 1; i <= int(DitherMethod::Stucki); ++i) {  // None is a hard threshold: it is checked below
        const auto method = DitherMethod(i);
        CAPTURE(dither_method_name(method));
        Image out = ramp;
        REQUIRE(quantize(out, bit, method).ok());
        int quarter[4] = {0, 0, 0, 0};  // white pixels in each quarter of the width
        for (int y = 0; y < h; ++y)
            for (int x = 0; x < w; ++x) {
                const std::uint8_t v = out.rgba[(std::size_t(y) * w + x) * 4];
                CHECK((v == 0 || v == 255));
                if (v == 255) ++quarter[x * 4 / w];
            }
        CHECK(quarter[0] < quarter[1]);
        CHECK(quarter[1] < quarter[2]);
        CHECK(quarter[2] < quarter[3]);
        CHECK(quarter[0] < h * w / 4 / 2);      // the dark quarter is mostly black
        CHECK(quarter[3] > h * w / 4 * 3 / 4);  // the light quarter is mostly white
        results.push_back(out.rgba);
    }
    for (std::size_t a = 0; a < results.size(); ++a)
        for (std::size_t b = a + 1; b < results.size(); ++b) CHECK(results[a] != results[b]);

    Image hard = ramp;
    REQUIRE(quantize(hard, bit, DitherMethod::None).ok());
    int flips = 0;
    for (int x = 1; x < w; ++x) flips += hard.rgba[std::size_t(x) * 4] != hard.rgba[std::size_t(x - 1) * 4];
    CHECK(flips == 1);  // one step from black to white
}

TEST_CASE("quantize: alpha is kept, transparent pixels are untouched, errors teach") {
    Image img;
    img.width = 2;
    img.height = 2;
    img.rgba = {250, 250, 250, 255, 12, 34, 56, 0, 10, 10, 10, 128, 240, 240, 240, 1};
    const Image before = img;
    REQUIRE(quantize(img, *builtin_palette("1bit"), DitherMethod::FloydSteinberg).ok());
    CHECK(std::vector<std::uint8_t>(img.rgba.begin() + 4, img.rgba.begin() + 8) ==
          std::vector<std::uint8_t>{12, 34, 56, 0});
    CHECK(img.rgba[3] == 255);
    CHECK(img.rgba[11] == 128);
    CHECK(img.rgba[15] == 1);
    CHECK(img.rgba[0] == 255);
    CHECK(img.rgba[8] == 0);

    auto indices = quantize_indices(before, *builtin_palette("1bit"), DitherMethod::None);
    REQUIRE(indices.ok());
    CHECK(*indices == std::vector<std::int16_t>{1, -1, 0, 1});

    Image untouched = before;
    auto empty = quantize(untouched, Palette{}, DitherMethod::None);
    CHECK(!empty.ok());
    CHECK(!empty.error().hint.empty());
    CHECK(untouched.rgba == before.rgba);
    Image tooBig;
    tooBig.width = 8193;
    tooBig.height =
        8192;  // 2^26 + 8192 pixels, over the cap; checked before anything is allocated (no pixel data given)
    tooBig.rgba.resize(16);
    auto big = quantize(tooBig, *builtin_palette("1bit"), DitherMethod::None);
    CHECK(!big.ok());
}
