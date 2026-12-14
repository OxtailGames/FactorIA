#include "sprite_fx.h"

#include <algorithm>
#include <cmath>

#include "render_internal.h"

namespace fa::render {

// The table is the same kind of image as the skin palettes (Gpu::write_palette_image): one width.
static_assert(kSpriteFxWidth == kPrevPaletteWidth, "the SpriteFx table has the palette image's width");

namespace {

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
float px_of(float v) { return std::clamp(finite_or(v, 0.0f), 0.0f, kSpriteFxMaxPixels); }
float alpha_of(const Color& c) { return std::clamp(finite_or(c.a, 0.0f), 0.0f, 1.0f); }

void put(std::vector<float>& out, float a, float b, float c, float d) {
    out.push_back(finite_or(a, 0.0f));
    out.push_back(finite_or(b, 0.0f));
    out.push_back(finite_or(c, 0.0f));
    out.push_back(finite_or(d, 0.0f));
}
void put_rgba(std::vector<float>& out, const Color& c, float a) { put(out, c.r, c.g, c.b, a); }

float clamp_to(float v, float lo, float hi) { return std::clamp(finite_or(v, 0.0f), lo, hi); }
constexpr float kPi = 3.14159265358979f;

// The rings the shader walks for a width: one up to a pixel (its 8 neighbours at the width), two up to 3, then three. From a width of 1 the
// first ring lies at exactly one pixel and the last at the width (quad_fx.glsl, fa_fx_ring). A loop bound the table carries, so nothing
// unrolls it.
float rings_of(float width) { return width <= 1.0f ? 1.0f : width <= 3.0f ? 2.0f : 3.0f; }

// The part of a clock in cycles: `rate` cycles a second at `time` seconds, reduced in double to 0..1 (a float of the game time would not
// resolve a frame after hours).
float cycles_of(double rate, double time) {
    const double c = rate * time;
    return float(c - std::floor(c));
}
// The glow's rings: a ring about every 1.5 pixels of radius, at least 2 and at most 6.
float glow_rings_of(float radius) { return std::clamp(std::ceil(radius / 1.5f), 2.0f, 6.0f); }

// How many pairs of the palette swap are in use: the pairs whose From and To have alpha (an unused slot has alpha 0).
int palette_pairs(const SpriteFx& fx, const Color* from[], const Color* to[]) {
    const Color* f[4] = {&fx.paletteFrom0, &fx.paletteFrom1, &fx.paletteFrom2, &fx.paletteFrom3};
    const Color* t[4] = {&fx.paletteTo0, &fx.paletteTo1, &fx.paletteTo2, &fx.paletteTo3};
    int n = 0;
    for (int i = 0; i < kSpriteFxMaxPalettePairs; ++i) {
        if (alpha_of(*f[i]) <= 0.0f || alpha_of(*t[i]) <= 0.0f) continue;
        if (from) from[n] = f[i];
        if (to) to[n] = t[i];
        ++n;
    }
    return n;
}

// A direction in degrees in the sprite's own axes (x right, y up) as a unit vector in the uv axes of the picture: v runs down, and
// a flipped sprite has its uv rectangle reversed.
void uv_direction(float degrees, bool flipX, bool flipY, float& du, float& dv) {
    const float rad = finite_or(degrees, 0.0f) * 3.14159265358979f / 180.0f;
    du = std::cos(rad) * (flipX ? -1.0f : 1.0f);
    dv = -std::sin(rad) * (flipY ? -1.0f : 1.0f);
}

}  // namespace

int sprite_fx_mask(const SpriteFx& fx, bool reduceMotion) {
    int mask = 0;
    if (px_of(fx.outlineWidth) > 0.0f && alpha_of(fx.outlineColor) > 0.0f) mask |= kSfxOutline;
    if (px_of(fx.innerOutlineWidth) > 0.0f && alpha_of(fx.innerOutlineColor) > 0.0f) mask |= kSfxInnerOutline;
    if (finite_or(fx.flashAmount, 0.0f) > 0.0f) mask |= kSfxFlash;
    if (finite_or(fx.shineWidth, 0.0f) > 0.0f && finite_or(fx.shineProgress, 0.0f) > 0.0f && fx.shineProgress < 1.0f &&
        alpha_of(fx.shineColor) > 0.0f)
        mask |= kSfxShine;
    if (finite_or(fx.glowAmount, 0.0f) > 0.0f && px_of(fx.glowRadius) > 0.0f && alpha_of(fx.glowColor) > 0.0f)
        mask |= kSfxGlow;
    if (finite_or(fx.dissolveAmount, 0.0f) > 0.0f) mask |= kSfxDissolve;
    if (finite_or(fx.burnAmount, 0.0f) > 0.0f) mask |= kSfxBurn;
    if (alpha_of(fx.shadowColor) > 0.0f) mask |= kSfxShadow;
    // Part 2. The glitch is a flashing effect: with reduce motion it is not drawn at all.
    if (!reduceMotion && finite_or(fx.glitchAmount, 0.0f) > 0.0f && px_of(fx.glitchShift) > 0.0f) mask |= kSfxGlitch;
    if (px_of(fx.colorSplitAmount) > 0.0f) mask |= kSfxColorSplit;
    if (std::fabs(finite_or(fx.waveAmplitude.x, 0.0f)) > 0.0f || std::fabs(finite_or(fx.waveAmplitude.y, 0.0f)) > 0.0f)
        mask |= kSfxWave;
    if (finite_or(fx.wobbleAmount, 0.0f) > 0.0f) mask |= kSfxWobble;
    if (finite_or(fx.pixelateSize, 0.0f) > 1.0f) mask |= kSfxPixelate;
    if (std::fabs(std::fmod(finite_or(fx.hueShift, 0.0f), 360.0f)) > 0.01f) mask |= kSfxHue;
    if (finite_or(fx.paletteAmount, 0.0f) > 0.0f && palette_pairs(fx, nullptr, nullptr) > 0) mask |= kSfxPalette;
    if (finite_or(fx.hologramAmount, 0.0f) > 0.0f) mask |= kSfxHologram;
    if (finite_or(fx.gradientAmount, 0.0f) > 0.0f) mask |= kSfxGradient;
    if (std::fabs(finite_or(fx.windStrength, 0.0f)) > 0.0f || std::fabs(finite_or(fx.windLean, 0.0f)) > 0.0f)
        mask |= kSfxWind;
    return mask;
}

const SpriteFx* sprite_fx_in_wind(const SpriteFx& fx, const WindField& wind, Vec3 position, bool reduceMotion,
                                  SpriteFx& storage) {
    if (!(fx.sceneWind > 0.0f) || !std::isfinite(fx.sceneWind) || wind.calm()) return &fx;
    WindField field = wind;
    if (reduceMotion) field.gust = 0.0f;
    const Vec3 w2d = field.at_2d(position);                                   // world units a second
    const float scale = std::min(fx.sceneWind, 4.0f) / kWind2DUnitsPerMetre;  // back to m/s, times the multiplier
    const float wx = w2d.x * scale, wy = w2d.y * scale;
    const float speed = std::sqrt(wx * wx + wy * wy);
    if (!(speed > 0.0f)) return &fx;
    storage = fx;
    storage.windLean = std::clamp(finite_or(fx.windLean, 0.0f) + wx * kSpriteFxWindLeanPerMetre, -kSpriteFxMaxPixels,
                                  kSpriteFxMaxPixels);
    storage.windStrength = std::clamp(finite_or(fx.windStrength, 0.0f) + speed * kSpriteFxWindSwayPerMetre,
                                      -kSpriteFxMaxPixels, kSpriteFxMaxPixels);
    return &storage;
}

float sprite_fx_margin_px(const SpriteFx& fx, float frameW, float frameH, bool reduceMotion) {
    const int mask = sprite_fx_mask(fx, reduceMotion);
    float reach = 0.0f;
    if (mask & kSfxOutline) reach = std::max(reach, px_of(fx.outlineWidth));
    if (mask & kSfxGlow) reach = std::max(reach, px_of(fx.glowRadius));
    if (mask & kSfxShadow) {
        const float ox = std::clamp(finite_or(fx.shadowOffset.x, 0.0f), -kSpriteFxMaxPixels, kSpriteFxMaxPixels),
                    oy = std::clamp(finite_or(fx.shadowOffset.y, 0.0f), -kSpriteFxMaxPixels, kSpriteFxMaxPixels);
        reach = std::max(reach, std::max(std::fabs(ox), std::fabs(oy)) +
                                    std::clamp(finite_or(fx.shadowSoftness, 0.0f), 0.0f, 16.0f));
    }
    // The effects that move the picture: each moves a pixel by at most its amplitude (the wind and the wave in one direction each), and
    // they add up, so the outer effects reach that much farther.
    float warp = 0.0f;
    if (mask & kSfxGlitch) warp += px_of(fx.glitchShift);
    if (mask & kSfxColorSplit) warp += px_of(fx.colorSplitAmount);
    if (mask & kSfxWave)
        warp += std::max(px_of(std::fabs(finite_or(fx.waveAmplitude.x, 0.0f))),
                         px_of(std::fabs(finite_or(fx.waveAmplitude.y, 0.0f))));
    if (mask & kSfxWind)  // reduce motion: no sway, only the lean
        warp +=
            std::min(kSpriteFxMaxPixels, (reduceMotion ? 0.0f : px_of(std::fabs(finite_or(fx.windStrength, 0.0f)))) +
                                             px_of(std::fabs(finite_or(fx.windLean, 0.0f))));
    if (mask & kSfxWobble) {
        // The picture grows by 1 / (1 - amount) at the most, about its centre.
        const float a = std::clamp(finite_or(fx.wobbleAmount, 0.0f), 0.0f, 0.5f);
        const float half = 0.5f * std::max(std::max(finite_or(frameW, 0.0f), finite_or(frameH, 0.0f)), 0.0f);
        warp += half * (1.0f / (1.0f - a) - 1.0f);
    }
    reach += warp;
    return reach > 0.0f ? std::min(std::ceil(reach) + 1.0f, kSpriteFxMaxMargin) : 0.0f;
}

int pack_sprite_fx(const SpriteFx& fx, const SpriteFxFrame& fr, std::vector<float>& out) {
    const int mask = sprite_fx_mask(fx, fr.reduceMotion);
    if (mask == 0) return 0;
    const std::size_t first = out.size();
    out.reserve(first + std::size_t(kSpriteFxMaxTexels) * 4);
    const float noise = std::clamp(finite_or(fx.noiseScale, 4.0f), 0.5f, kSpriteFxMaxPixels);
    // The clock of the moving effects: the game time, or 0 with reduce motion (they stand at the pose of time 0). The shader never sees the
    // time: each moving effect carries its own phase, reduced here in double (see the sections).
    const double clock = fr.reduceMotion || !std::isfinite(fr.time) ? 0.0 : std::max(fr.time, 0.0);
    put(out, float(mask), fr.grid ? 1.0f : 0.0f, noise, 0);
    if (fr.grid)
        put(out, fr.origin[0], fr.origin[1], fr.stride[0], fr.stride[1]);
    else
        put(out, std::min(fr.lo[0], fr.hi[0]), std::min(fr.lo[1], fr.hi[1]), std::max(fr.lo[0], fr.hi[0]),
            std::max(fr.lo[1], fr.hi[1]));
    put(out, std::max(std::fabs(fr.uvPerPx[0]), 1e-9f), std::max(std::fabs(fr.uvPerPx[1]), 1e-9f), fr.size[0],
        fr.size[1]);
    if (mask & kSfxOutline) {
        put_rgba(out, fx.outlineColor, alpha_of(fx.outlineColor));
        put(out, px_of(fx.outlineWidth), rings_of(px_of(fx.outlineWidth)), 0, 0);
    }
    if (mask & kSfxInnerOutline) {
        put_rgba(out, fx.innerOutlineColor, alpha_of(fx.innerOutlineColor));
        put(out, px_of(fx.innerOutlineWidth), rings_of(px_of(fx.innerOutlineWidth)), 0, 0);
    }
    if (mask & kSfxFlash) put_rgba(out, fx.flashColor, std::clamp(fx.flashAmount, 0.0f, 1.0f));
    if (mask & kSfxShine) {
        float du, dv;
        uv_direction(fx.shineAngle, fr.flipX, fr.flipY, du, dv);
        put_rgba(out, fx.shineColor, alpha_of(fx.shineColor));
        put(out, fx.shineProgress, std::clamp(fx.shineWidth, 0.0f, 1.0f), du, dv);
    }
    if (mask & kSfxGlow) {
        put_rgba(out, fx.glowColor, std::clamp(fx.glowAmount, 0.0f, 1.0f) * alpha_of(fx.glowColor));
        put(out, px_of(fx.glowRadius), glow_rings_of(px_of(fx.glowRadius)), 0, 0);
    }
    if (mask & kSfxDissolve) {
        put_rgba(out, fx.dissolveEdgeColor, std::clamp(fx.dissolveAmount, 0.0f, 1.0f));
        put(out, std::clamp(finite_or(fx.dissolveEdgeWidth, 0.0f), 0.0f, 1.0f), alpha_of(fx.dissolveEdgeColor), 0, 0);
    }
    if (mask & kSfxBurn) {
        float du, dv;
        uv_direction(fx.burnAngle, fr.flipX, fr.flipY, du, dv);
        put_rgba(out, fx.burnEdgeColor, std::clamp(fx.burnAmount, 0.0f, 1.0f));
        put_rgba(out, fx.burnCharColor, alpha_of(fx.burnCharColor));
        put(out, std::clamp(finite_or(fx.burnEdgeWidth, 0.0f), 0.0f, 1.0f), du, dv, alpha_of(fx.burnEdgeColor));
    }
    if (mask & kSfxShadow) {
        const float ox = std::clamp(finite_or(fx.shadowOffset.x, 0.0f), -kSpriteFxMaxPixels, kSpriteFxMaxPixels),
                    oy = std::clamp(finite_or(fx.shadowOffset.y, 0.0f), -kSpriteFxMaxPixels, kSpriteFxMaxPixels);
        put_rgba(out, fx.shadowColor, alpha_of(fx.shadowColor));
        // A shadow 2 pixels to the right and 2 down is +2 along u (not flipped) and +2 along v (v runs down).
        const float soft = std::clamp(finite_or(fx.shadowSoftness, 0.0f), 0.0f, 16.0f);
        put(out, ox * (fr.flipX ? -1.0f : 1.0f), -oy * (fr.flipY ? -1.0f : 1.0f), soft, soft > 0.0f ? 8.0f : 0.0f);
    }
    // ---- part 2, in bit order
    if (mask & kSfxGlitch)
        put(out, std::clamp(fx.glitchAmount, 0.0f, 1.0f), clamp_to(fx.glitchBandHeight, 1.0f, kSpriteFxMaxPixels),
            px_of(fx.glitchShift), float(std::fmod(std::floor(clamp_to(fx.glitchSpeed, 0.0f, 60.0f) * clock), 1024.0)));
    if (mask & kSfxColorSplit) {
        float du, dv;
        uv_direction(fx.colorSplitAngle, fr.flipX, fr.flipY, du, dv);
        const float d = px_of(fx.colorSplitAmount);
        put(out, du * d, dv * d, 0, 0);
    }
    if (mask & kSfxWave)
        put(out, clamp_to(fx.waveAmplitude.x, -kSpriteFxMaxPixels, kSpriteFxMaxPixels),
            clamp_to(fx.waveAmplitude.y, -kSpriteFxMaxPixels, kSpriteFxMaxPixels),
            clamp_to(fx.waveLength, 2.0f, 256.0f), cycles_of(clamp_to(fx.waveSpeed, -20.0f, 20.0f), clock));
    if (mask & kSfxWobble)
        put(out, clamp_to(fx.wobbleAmount, 0.0f, 0.5f), cycles_of(clamp_to(fx.wobbleSpeed, 0.0f, 20.0f), clock), 0, 0);
    if (mask & kSfxPixelate) put(out, clamp_to(fx.pixelateSize, 1.0f, kSpriteFxMaxPixels), 0, 0, 0);
    if (mask & kSfxHue) {
        const float rad = std::fmod(finite_or(fx.hueShift, 0.0f), 360.0f) * kPi / 180.0f;
        put(out, std::cos(rad), std::sin(rad), 0, 0);
    }
    if (mask & kSfxPalette) {
        const Color* from[kSpriteFxMaxPalettePairs];
        const Color* to[kSpriteFxMaxPalettePairs];
        const int n = palette_pairs(fx, from, to);
        put(out, std::clamp(finite_or(fx.paletteAmount, 0.0f), 0.0f, 1.0f),
            std::max(clamp_to(fx.paletteTolerance, 0.0f, 1.0f), 0.01f), float(n), 0);
        for (int i = 0; i < n; ++i) {
            put(out, from[i]->r, from[i]->g, from[i]->b, 0);
            put(out, to[i]->r, to[i]->g, to[i]->b, alpha_of(*to[i]));
        }
    }
    if (mask & kSfxHologram) {
        put_rgba(out, fx.hologramColor, std::clamp(fx.hologramAmount, 0.0f, 1.0f));
        // Reduce motion: no flicker and the lines do not crawl.
        put(out, clamp_to(fx.hologramLineSize, 1.0f, kSpriteFxMaxPixels),
            fr.reduceMotion ? 0.0f : std::clamp(finite_or(fx.hologramFlicker, 0.0f), 0.0f, 1.0f),
            cycles_of(clamp_to(fx.hologramScroll, -20.0f, 20.0f), clock),
            float(std::fmod(std::floor(clock * 24.0), 1024.0)));
    }
    if (mask & kSfxGradient) {
        float du, dv;
        uv_direction(fx.gradientAngle, fr.flipX, fr.flipY, du, dv);
        put_rgba(out, fx.gradientColorA, std::clamp(fx.gradientAmount, 0.0f, 1.0f));
        put(out, fx.gradientColorB.r, fx.gradientColorB.g, fx.gradientColorB.b, std::atan2(dv, du));
    }
    if (mask & kSfxWind) {
        // The picture moves along +u by `strength` at the top; a flipped sprite has its u reversed. Its top is where v is lowest, unless
        // flipped upside down.
        const float su = fr.flipX ? -1.0f : 1.0f;
        // The sway's phase (in cycles): the speed on the clock, plus a fixed offset of the entity's x so a row of plants does not sway as
        // one. Reduce motion: no sway at all (the lean stays).
        const double phase =
            double(clamp_to(fx.windSpeed, 0.0f, 20.0f)) * clock + double(fr.worldX) * kSpriteFxWindPhasePerUnit;
        const float strength =
            fr.reduceMotion ? 0.0f : clamp_to(fx.windStrength, -kSpriteFxMaxPixels, kSpriteFxMaxPixels);
        put(out, strength * su, cycles_of(1.0, phase),
            clamp_to(fx.windLean, -kSpriteFxMaxPixels, kSpriteFxMaxPixels) * su, fr.flipY ? 0.0f : 1.0f);
    }
    return int((out.size() - first) / 4);
}

int append_sprite_fx_glyph(std::vector<float>& out, int glyph, int pass, const float lo[2], const float hi[2]) {
    const int rel = int(out.size() / 4);
    // Minus the distance back to the row: a mask is never negative, so a negative first value is how the shader tells a glyph. The noise
    // cell makes the dissolve of one letter differ from the next.
    put(out, -float(rel), float(glyph & 1023), float(glyph >> 10), float(pass));
    put(out, std::min(lo[0], hi[0]), std::min(lo[1], hi[1]), std::max(lo[0], hi[0]), std::max(lo[1], hi[1]));
    return rel;
}

}  // namespace fa::render
