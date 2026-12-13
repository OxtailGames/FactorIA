#include "sprite_fx.h"

#include <algorithm>
#include <cmath>

namespace fa::render {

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

// A direction in degrees in the sprite's own axes (x right, y up) as a unit vector in the uv axes of the picture: v runs down, and
// a flipped sprite has its uv rectangle reversed.
void uv_direction(float degrees, bool flipX, bool flipY, float& du, float& dv) {
    const float rad = finite_or(degrees, 0.0f) * 3.14159265358979f / 180.0f;
    du = std::cos(rad) * (flipX ? -1.0f : 1.0f);
    dv = -std::sin(rad) * (flipY ? -1.0f : 1.0f);
}

}  // namespace

int sprite_fx_mask(const SpriteFx& fx) {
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
    return mask;
}

float sprite_fx_margin_px(const SpriteFx& fx) {
    const int mask = sprite_fx_mask(fx);
    float reach = 0.0f;
    if (mask & kSfxOutline) reach = std::max(reach, px_of(fx.outlineWidth));
    if (mask & kSfxGlow) reach = std::max(reach, px_of(fx.glowRadius));
    if (mask & kSfxShadow) {
        const float ox = std::clamp(finite_or(fx.shadowOffset.x, 0.0f), -kSpriteFxMaxPixels, kSpriteFxMaxPixels),
                    oy = std::clamp(finite_or(fx.shadowOffset.y, 0.0f), -kSpriteFxMaxPixels, kSpriteFxMaxPixels);
        reach = std::max(reach, std::max(std::fabs(ox), std::fabs(oy)) +
                                    std::clamp(finite_or(fx.shadowSoftness, 0.0f), 0.0f, 16.0f));
    }
    return reach > 0.0f ? std::ceil(reach) + 1.0f : 0.0f;
}

int pack_sprite_fx(const SpriteFx& fx, const SpriteFxFrame& fr, std::vector<float>& out) {
    const int mask = sprite_fx_mask(fx);
    if (mask == 0) return 0;
    const std::size_t first = out.size();
    out.reserve(first + std::size_t(kSpriteFxMaxTexels) * 4);
    const float noise = std::clamp(finite_or(fx.noiseScale, 4.0f), 0.5f, kSpriteFxMaxPixels);
    put(out, float(mask), fr.grid ? 1.0f : 0.0f, noise, 0.0f);
    if (fr.grid)
        put(out, fr.origin[0], fr.origin[1], fr.stride[0], fr.stride[1]);
    else
        put(out, std::min(fr.lo[0], fr.hi[0]), std::min(fr.lo[1], fr.hi[1]), std::max(fr.lo[0], fr.hi[0]),
            std::max(fr.lo[1], fr.hi[1]));
    put(out, std::max(std::fabs(fr.uvPerPx[0]), 1e-9f), std::max(std::fabs(fr.uvPerPx[1]), 1e-9f), fr.size[0], fr.size[1]);
    if (mask & kSfxOutline) {
        put_rgba(out, fx.outlineColor, alpha_of(fx.outlineColor));
        put(out, px_of(fx.outlineWidth), 0, 0, 0);
    }
    if (mask & kSfxInnerOutline) {
        put_rgba(out, fx.innerOutlineColor, alpha_of(fx.innerOutlineColor));
        put(out, px_of(fx.innerOutlineWidth), 0, 0, 0);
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
        put(out, px_of(fx.glowRadius), 0, 0, 0);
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
        put(out, ox * (fr.flipX ? -1.0f : 1.0f), -oy * (fr.flipY ? -1.0f : 1.0f),
            std::clamp(finite_or(fx.shadowSoftness, 0.0f), 0.0f, 16.0f), 0);
    }
    return int((out.size() - first) / 4);
}

}  // namespace fa::render
