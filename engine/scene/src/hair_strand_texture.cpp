// The strand texture generator of hair cards (hair_strand_texture.h).
#include "fa/scene/hair_strand_texture.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <string>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/math.h"

namespace fa {

namespace {

constexpr float kTwoPi = 6.28318530717958647692f;

std::uint64_t mix64(std::uint64_t x) {
    x += 0x9E3779B97F4A7C15ull;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBull;
    return x ^ (x >> 31);
}
// A value in [0, 1) that depends only on (seed, index, channel).
float hash01(std::uint32_t seed, std::uint32_t index, std::uint32_t channel) {
    const std::uint64_t h = mix64((std::uint64_t(seed) << 40) ^ (std::uint64_t(index) << 8) ^ channel);
    return float(h >> 40) * (1.0f / 16777216.0f);
}

struct Strand {
    float center = 0;     // across u, 0..1
    float halfWidth = 0;  // across u
    float freq = 1, phase = 0, amp = 0;
    float clumpFreq = 1, clumpPhase = 0, clumpAmp = 0;
    float tone = 0.5f;
};

float smoothstep(float e0, float e1, float x) {
    const float t = saturate((x - e0) / (e1 - e0));
    return t * t * (3.0f - 2.0f * t);
}

// Where the strand is across the card (u offset from its centre) at v, and the slope du/dv of that bend.
void bend_of(const Strand& s, float v, float& offset, float& slope) {
    float sa, ca, sb, cb;
    det::sin_cos(kTwoPi * (s.freq * v + s.phase), sa, ca);
    det::sin_cos(kTwoPi * (s.clumpFreq * v + s.clumpPhase), sb, cb);
    // The bend grows from the root (v = 0), where the strand starts straight.
    offset = (s.amp * sa + s.clumpAmp * sb) * v;
    slope =
        (s.amp * ca * kTwoPi * s.freq + s.clumpAmp * cb * kTwoPi * s.clumpFreq) * v + (s.amp * sa + s.clumpAmp * sb);
}

std::uint8_t to_byte(float v) { return std::uint8_t(saturate(v) * 255.0f + 0.5f); }

}  // namespace

Result<Image> make_hair_strand_texture(const HairTextureOptions& o) {
    if (o.width < kHairTextureMinSize || o.width > kHairTextureMaxSize || o.height < kHairTextureMinSize ||
        o.height > kHairTextureMaxSize)
        return make_error(std::format("the hair texture size {} x {} is outside {}..{} pixels", o.width, o.height,
                                      kHairTextureMinSize, kHairTextureMaxSize),
                          "Use a width and height from 8 to 4096 (256 x 256 is a good card).");
    if (o.strands < 1 || o.strands > kHairTextureMaxStrands || o.strands > o.width / 2)
        return make_error(
            std::format("{} strands do not fit a texture {} pixels wide (1..{}, and at least 2 pixels each)", o.strands,
                        o.width, std::min(kHairTextureMaxStrands, o.width / 2)),
            "Lower `strands` or make the texture wider.");
    if (o.clumps < 1 || o.clumps > o.strands)
        return make_error(std::format("clumps is {} but there are {} strands", o.clumps, o.strands),
                          "`clumps` groups neighbouring strands: use 1.." + std::to_string(o.strands) + ".");
    if (!(o.rootAlpha >= 0 && o.rootAlpha <= 1) || !(o.tipAlpha >= 0 && o.tipAlpha <= 1) ||
        !(o.wobble >= 0 && o.wobble <= 1))
        return make_error("rootAlpha, tipAlpha and wobble must be numbers from 0 to 1",
                          "Typical: rootAlpha 1, tipAlpha 0, wobble 0.35.");

    // Strands in a row across u, each with its own width, bend and tone; the clump a strand belongs to shares a bend and a tone.
    std::vector<Strand> strands(std::size_t(o.strands));
    const float cell = 1.0f / float(o.strands);
    for (int k = 0; k < o.strands; ++k) {
        Strand& s = strands[std::size_t(k)];
        const std::uint32_t id = std::uint32_t(k);
        const std::uint32_t clump = std::uint32_t(std::int64_t(k) * o.clumps / o.strands);
        s.center = (float(k) + 0.5f + (hash01(o.seed, id, 1) - 0.5f) * 0.3f) * cell;
        s.halfWidth = cell * (0.30f + 0.18f * hash01(o.seed, id, 2));
        s.freq = 0.8f + 1.4f * hash01(o.seed, id, 3);
        s.phase = hash01(o.seed, id, 4);
        s.amp = o.wobble * cell * 0.5f * hash01(o.seed, id, 5);
        s.clumpFreq = 0.5f + 0.9f * hash01(o.seed, clump, 6 + 100);
        s.clumpPhase = hash01(o.seed, clump, 7 + 100);
        s.clumpAmp = o.wobble * cell * 1.5f * hash01(o.seed, clump, 8 + 100);
        s.tone = saturate(0.2f + 0.5f * hash01(o.seed, clump, 9 + 100) + 0.3f * hash01(o.seed, id, 10));
    }

    Image img;
    img.width = o.width;
    img.height = o.height;
    img.rgba.assign(std::size_t(o.width) * std::size_t(o.height) * 4, 0);
    for (int y = 0; y < o.height; ++y) {
        const float v = (float(y) + 0.5f) / float(o.height);
        const float along = lerp(o.rootAlpha, o.tipAlpha, v);
        // Strands thin towards the tip so they end in points.
        const float thin = 1.0f - 0.6f * v;
        for (int x = 0; x < o.width; ++x) {
            const float u = (float(x) + 0.5f) / float(o.width);
            const int home = std::min(o.strands - 1, int(u * float(o.strands)));
            float bestAlpha = 0, bestSlope = 0;
            int best = -1;
            for (int dk = -1; dk <= 1; ++dk) {
                const int k = (home + dk + o.strands) % o.strands;
                const Strand& s = strands[std::size_t(k)];
                float offset, slope;
                bend_of(s, v, offset, slope);
                float d = u - (s.center + offset);
                d -= std::floor(d + 0.5f);  // the picture tiles across u
                const float half = s.halfWidth * thin;
                const float a = 1.0f - smoothstep(half * 0.45f, half, std::fabs(d));
                if (a > bestAlpha) {
                    bestAlpha = a;
                    best = k;
                    bestSlope = slope;
                }
            }
            std::uint8_t* px = &img.rgba[(std::size_t(y) * std::size_t(o.width) + std::size_t(x)) * 4];
            float dx = 0, dy = -1, tone = 0.5f;
            if (best >= 0) {
                // The flow runs along the strand towards the tip: across the card by the slope du/dv.
                const float ratio = float(o.width) / float(o.height);
                // The shader's frame is (mesh tangent = growing u, bitangent = growing v with v up = towards the ROOT), so towards the tip is -y.
                const float fx = bestSlope * ratio, fy = -1.0f;
                const float len = std::sqrt(fx * fx + fy * fy);
                dx = fx / len;
                dy = fy / len;
                tone = strands[std::size_t(best)].tone;
            }
            px[0] = to_byte(0.5f + 0.5f * dx);
            px[1] = to_byte(0.5f + 0.5f * dy);
            px[2] = to_byte(tone);
            px[3] = to_byte(bestAlpha * along);
        }
    }
    return img;
}

Image make_hair_strand_color_texture(const Image& strand) {
    Image out;
    out.width = strand.width;
    out.height = strand.height;
    out.rgba.resize(strand.rgba.size());
    for (std::size_t px = 0; px + 3 < strand.rgba.size(); px += 4) {
        const std::uint8_t tone = strand.rgba[px + 2];
        out.rgba[px] = out.rgba[px + 1] = out.rgba[px + 2] = tone;
        out.rgba[px + 3] = strand.rgba[px + 3];
    }
    return out;
}

}  // namespace fa
