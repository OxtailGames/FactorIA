// Draws a text layout: the glyphs of every colour and weight as ONE item of the glyph atlas (so one batch), then the pictures
// of a rich text, one item per texture they come from. The character effects of the markup ([wave], [shake], [pulse],
// [rainbow], [fade]) are evaluated here, per glyph, on the CPU: they change the vertices, never the layout, the item count or
// the shader.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>

#include "fa/render/text_reveal.h"
#include "frame.h"
#include "sprite_fx.h"

namespace fa::render {

namespace {

constexpr double kTwoPi = 6.283185307179586476925286766559;

// A 32-bit integer hash (a finalizer with good avalanche): the whole source of the jitter of [shake]. No rand(), no clock: the
// same glyph at the same step always jumps the same way.
std::uint32_t hash32(std::uint32_t x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    return x;
}

// -1 .. 1 from (glyph, step, which of the two axes)
float jitter(std::uint32_t glyph, std::int64_t step, std::uint32_t axis) {
    const std::uint32_t s = hash32(std::uint32_t(step) ^ hash32(std::uint32_t(step >> 32) + 0x9e3779b9u));
    const std::uint32_t h = hash32(s ^ hash32(glyph * 0x9e3779b1u + axis * 0x85ebca6bu + 1u));
    return float(double(h >> 8) / double(1u << 23) - 1.0);  // 24 bits: exact in a double and a float
}

double frac(double v) { return v - std::floor(v); }

// What the effects do to one glyph (or picture): an offset in local units, a size factor about its centre, a colour factor
// (the hue of a rainbow) and an alpha factor.
struct GlyphFx {
    float dx = 0, dy = 0, scale = 1;
    float r = 1, g = 1, b = 1, a = 1;
};

// A hue (0..1, wrapping) as a fully saturated colour.
void hue_rgb(double hue, GlyphFx& out) {
    const double h6 = frac(hue) * 6.0;
    out.r = float(std::clamp(std::abs(h6 - 3.0) - 1.0, 0.0, 1.0));
    out.g = float(std::clamp(2.0 - std::abs(h6 - 2.0), 0.0, 1.0));
    out.b = float(std::clamp(2.0 - std::abs(h6 - 4.0), 0.0, 1.0));
}

// The effects of glyph `fx` (TextQuad::fx), whose cluster starts at code point `ch`, at `motion.time`. Reduce motion: wave, shake
// and pulse stand still; rainbow and fade keep going at a quarter of their speed and never above one cycle a second.
GlyphFx glyph_fx(const TextLayout& lay, std::uint16_t fx, std::int32_t ch, const TextMotion& motion) {
    GlyphFx out;
    if (fx == 0 || std::size_t(fx) > lay.effects.size()) return out;
    const TextEffectSet& set = lay.effects[std::size_t(fx) - 1];
    const double t = std::isfinite(motion.time) ? double(motion.time) : 0.0;
    const bool still = motion.reduceMotion;
    const auto position = [&](TextEffectKind kind, const TextEffectParams*& p) {
        p = &set.effect[int(kind)];
        if (!p->enabled || p->span < 0 || std::size_t(p->span) >= lay.spans.size()) return -1;
        return std::max(0, int(ch) - lay.spans[std::size_t(p->span)].start);
    };
    const auto rate = [&](double speed) { return still ? std::min(speed * 0.25, 1.0) : speed; };
    const double em = lay.em;
    const TextEffectParams* p = nullptr;
    if (!still) {
        if (const int i = position(TextEffectKind::Wave, p); i >= 0) {
            const double phase = double(p->params[1]) * double(i) - double(p->params[2]) * t;
            out.dy += float(double(p->params[0]) * em * std::sin(kTwoPi * frac(phase)));
        }
        if (const int i = position(TextEffectKind::Shake, p); i >= 0) {
            const std::int64_t step = std::int64_t(std::floor(t * double(p->params[1])));
            out.dx += float(double(p->params[0]) * em * double(jitter(std::uint32_t(ch), step, 0)));
            out.dy += float(double(p->params[0]) * em * double(jitter(std::uint32_t(ch), step, 1)));
        }
        if (position(TextEffectKind::Pulse, p) >= 0) {
            const double wave =
                0.5 - 0.5 * std::cos(kTwoPi * frac(double(p->params[1]) * t));  // 0 at rest, 1 at the peak
            out.scale = float(1.0 + (double(p->params[0]) - 1.0) * wave);
        }
    }
    if (const int i = position(TextEffectKind::Rainbow, p); i >= 0)
        hue_rgb(rate(double(p->params[0])) * t + double(p->params[1]) * double(i), out);
    if (position(TextEffectKind::Fade, p) >= 0) {
        const double wave = 0.5 + 0.5 * std::cos(kTwoPi * frac(rate(double(p->params[1])) * t));  // 1 at rest
        out.a = float(double(p->params[0]) + (1.0 - double(p->params[0])) * wave);
    }
    return out;
}

// The rectangle of a glyph or picture with the offset and the size factor of `g`, the size about the rectangle's centre.
void moved_rect(const GlyphFx& g, float x0, float y0, float x1, float y1, float& ox0, float& oy0, float& ox1,
                float& oy1) {
    if (g.scale == 1.0f) {  // no size change: the corners only shift (and a rest pose keeps the layout's own numbers)
        ox0 = x0 + g.dx;
        ox1 = x1 + g.dx;
        oy0 = y0 + g.dy;
        oy1 = y1 + g.dy;
        return;
    }
    const float cx = (x0 + x1) * 0.5f, cy = (y0 + y1) * 0.5f;
    ox0 = cx + (x0 - cx) * g.scale + g.dx;
    ox1 = cx + (x1 - cx) * g.scale + g.dx;
    oy0 = cy + (y0 - cy) * g.scale + g.dy;
    oy1 = cy + (y1 - cy) * g.scale + g.dy;
}

}  // namespace

int emit_text(QuadList& list, const Mat4& m, bool screen, const TextLayout& lay, Color color, Fonts& fonts,
              Assets& assets, int layer, float secondary, const Rect& clip, int visible, Color tint,
              const MaterialRef& material, const TextMotion& motion) {
    // The reveal: how far through its appearance a grapheme cluster is (1 = at rest or no reveal, <= 0 = not yet there).
    const std::vector<float>* revealStart = motion.revealStart;
    const auto progress = [&](std::int32_t grapheme) -> float {
        if (!revealStart || grapheme < 0 || std::size_t(grapheme) >= revealStart->size()) return 1.0f;
        const float start = (*revealStart)[std::size_t(grapheme)];
        if (!(motion.revealDuration > 0)) return motion.revealElapsed >= start ? 1.0f : 0.0f;
        return std::clamp((motion.revealElapsed - start) / motion.revealDuration, 0.0f, 1.0f);
    };
    const auto shown = [&](std::int32_t grapheme) {
        return (visible < 0 || grapheme < visible) && (!revealStart || progress(grapheme) > 0.0f);
    };
    // What the reveal does to one glyph, added to the effects of the markup: an alpha factor, a size factor about the glyph's
    // centre and an offset in local units.
    const auto reveal_fx = [&](std::int32_t grapheme, GlyphFx& g) {
        const float p = progress(grapheme);
        if (p >= 1.0f) return;
        const TextGlyphReveal r = text_reveal_glyph(motion.revealStyle, p, motion.reduceMotion);
        g.a *= r.alpha;
        g.scale *= r.scale;
        g.dx += r.dx * lay.em;
        g.dy += r.dy * lay.em;
    };
    const auto at_rest = [&](std::int32_t grapheme) { return !revealStart || progress(grapheme) >= 1.0f; };
    int drawn = 0;
    for (const TextQuad& q : lay.quads) drawn += shown(q.grapheme) ? 1 : 0;
    if (drawn > 0) {
        list.begin_item(layer, secondary, fonts.atlas(), SamplerKind::Linear, BlendMode::Alpha, clip);
        list.set_material(material);
        QuadEmitter em{list, m, screen, pack_color(color), kModeGlyph, 0};
        const std::uint32_t base = em.color;
        // SpriteFx on the Text (M105): one row for the whole text, then two texels per glyph (the glyph's own frame in the atlas, so an
        // outline never reaches into the neighbouring glyph of the atlas). The quads of a glyph grow by the reach of the effects.
        std::vector<float> fxRow;
        int fxShared = 0, fxGlyphs = 0, fxPass = 0;
        std::array<int, 2> passes{
            0, 0};  // the passes drawn, in order: 0 alone, or 1 (the layers under the glyphs) then 2 (the glyphs)
        int passCount = 1;
        const float atlasPx = float(std::max(1, fonts.atlas_size()));
        if (motion.fx && sprite_fx_mask(*motion.fx, motion.reduceMotion) != 0) {
            SpriteFxFrame frame;  // the frame of the row is not read: each glyph carries its own
            frame.uvPerPx[0] = frame.uvPerPx[1] = 1.0f / atlasPx;
            frame.time = motion.fxClock;
            frame.worldX = motion.fxWorldX;
            frame.reduceMotion = motion.reduceMotion;
            fxShared = pack_sprite_fx(*motion.fx, frame, fxRow);
            // An outline, glow or shadow is drawn under its own glyph: with the glyphs one after the other the outline of a letter would
            // cover the body of the one before. So a Text with one of them draws every glyph twice, the layers under all the glyphs first.
            // Every effect that draws under the glyph must be in this set (it is the list of quad_fx.glsl's "under the picture" layers).
            constexpr int kUnderLayers = kSfxOutline | kSfxGlow | kSfxShadow;
            if ((sprite_fx_mask(*motion.fx, motion.reduceMotion) & kUnderLayers) != 0) passes = {1, 2}, passCount = 2;
        }
        // One glyph quad: with effects, grown by their margin in atlas pixels (the uv continues linearly: outside the glyph's frame the
        // shader sees nothing) and pointing at its texel of the row.
        const auto glyph_rect = [&](float x0, float y0, float x1, float y1, float u0, float v0, float u1, float v1) {
            if (fxShared == 0 || !(u1 - u0 > 1e-9f) || !(v1 - v0 > 1e-9f)) {
                em.fxRow = 0;
                em.aux = em.halfW = 0.0f;
                if (fxPass != 1) em.rect(x0, y0, x1, y1, u0, v0, u1, v1);  // nothing is under a glyph that has no frame
                return;
            }
            const float lo[2] = {u0, v0}, hi[2] = {u1, v1};
            em.fxRow = float(append_sprite_fx_glyph(fxRow, fxGlyphs++, fxPass, lo, hi));
            // If the row is dropped at the cap, QuadList::flatten blanks the quads of the layers under the glyphs (aux -1) and shrinks the
            // others back to the glyph's frame (aux, halfW: the share of the grown quad that is margin along u and v).
            em.aux = fxPass == 1 ? -1.0f : 0.0f;
            em.halfW = 0.0f;
            const float margin =
                sprite_fx_margin_px(*motion.fx, (u1 - u0) * atlasPx, (v1 - v0) * atlasPx, motion.reduceMotion);
            if (margin <= 0.0f) {
                em.rect(x0, y0, x1, y1, u0, v0, u1, v1);
                return;
            }
            const float mu = margin / atlasPx;  // the margin in uv
            if (fxPass != 1) em.aux = mu / ((u1 - u0) + 2.0f * mu), em.halfW = mu / ((v1 - v0) + 2.0f * mu);
            const float sx = (x1 - x0) / (u1 - u0), sy = (y1 - y0) / (v1 - v0);  // local units per uv
            em.rect(x0 - mu * sx, y0 - mu * sy, x1 + mu * sx, y1 + mu * sy, u0 - mu, v0 - mu, u1 + mu, v1 + mu);
        };
        for (int pi = 0; pi < passCount; ++pi) {
            fxPass = passes[std::size_t(pi)];
            fxGlyphs = 0;
            for (const TextQuad& q : lay.quads) {
                if (!shown(q.grapheme)) continue;
                Color own = color;  // the Text's colour, or the run's RGB with the Text's opacity
                const bool run = q.color != 0 && std::size_t(q.color) <= lay.palette.size();
                if (run) {
                    const Color& c = lay.palette[std::size_t(q.color) - 1];
                    own = Color{c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a * color.a};
                }
                if (q.fx == 0 && at_rest(q.grapheme)) {
                    em.color = run ? pack_color(own) : base;
                    glyph_rect(q.x0, q.y0, q.x1, q.y1, q.u0, q.v0, q.u1, q.v1);
                    continue;
                }
                GlyphFx g = glyph_fx(lay, q.fx, q.fxChar, motion);
                reveal_fx(q.grapheme, g);
                em.color = pack_color(Color{own.r * g.r, own.g * g.g, own.b * g.b, own.a * g.a});
                float x0, y0, x1, y1;
                moved_rect(g, q.x0, q.y0, q.x1, q.y1, x0, y0, x1, y1);
                glyph_rect(x0, y0, x1, y1, q.u0, q.v0, q.u1, q.v1);
            }
        }
        if (fxShared != 0 && fxGlyphs > 0) list.set_sprite_fx(fxRow.data(), int(fxRow.size() / 4));
        list.end_item();
    }
    // The pictures: tinted by the opacity and the Tint only. Items of one texture merge into one batch when they follow each other.
    for (std::size_t d = 0; d < lay.iconDefs.size(); ++d) {
        bool any = false;
        for (const IconQuad& q : lay.icons) any = any || (std::size_t(q.def) == d && shown(q.grapheme));
        if (!any) continue;
        const RichIcon& def = lay.iconDefs[d];
        TextureAsset* tex = assets.texture(def.texture);
        const Vec2 lo = tex->uv(float(def.x), float(def.y)), hi = tex->uv(float(def.x + def.w), float(def.y + def.h));
        list.begin_item(layer, secondary, tex, SamplerKind::Linear, BlendMode::Alpha, clip);
        QuadEmitter em{list, m, screen, pack_color(Color{tint.r, tint.g, tint.b, color.a}), kModeTextured, 0};
        const std::uint32_t base = em.color;
        for (const IconQuad& q : lay.icons) {
            if (std::size_t(q.def) != d || !shown(q.grapheme)) continue;
            if (q.fx == 0 && at_rest(q.grapheme)) {
                em.color = base;
                em.rect(q.x0, q.y0, q.x1, q.y1, lo.x, lo.y, hi.x, hi.y);
                continue;
            }
            GlyphFx g = glyph_fx(lay, q.fx, q.fxChar, motion);  // a picture keeps its colours: no hue, only the alpha
            reveal_fx(q.grapheme, g);
            em.color = pack_color(Color{tint.r, tint.g, tint.b, color.a * g.a});
            float x0, y0, x1, y1;
            moved_rect(g, q.x0, q.y0, q.x1, q.y1, x0, y0, x1, y1);
            em.rect(x0, y0, x1, y1, lo.x, lo.y, hi.x, hi.y);
        }
        list.end_item();
    }
    return drawn;
}

}  // namespace fa::render
