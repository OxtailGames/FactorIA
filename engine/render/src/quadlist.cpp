#include <algorithm>
#include <cstring>

#include "frame.h"
#include "render_jobs.h"

namespace fa::render {

void QuadList::begin_item(int layer, float secondary, TextureAsset* tex, SamplerKind smp, BlendMode blend,
                          const Rect& clip) {
    cur_ = QuadItem{};
    cur_.layer = layer;
    cur_.secondary = secondary;
    cur_.seq = seq_++;
    cur_.firstVert = std::uint32_t(raw.size());
    cur_.tex = tex;
    cur_.smp = smp;
    cur_.blend = blend;
    cur_.clip = clip;
    cur_.lit = false;
    cur_.normal = nullptr;
    cur_.plain = true;
    cur_.opaque = false;
    open_ = true;
}

void QuadList::quad(const Vertex2D& a, const Vertex2D& b, const Vertex2D& c, const Vertex2D& d) {
    if (a.mode != float(kModeTextured)) cur_.plain = false;  // the four corners of a quad share its mode
    raw.push_back(a);
    raw.push_back(b);
    raw.push_back(c);
    raw.push_back(d);
}

void QuadList::end_item() {
    if (!open_) return;
    open_ = false;
    cur_.quadCount = std::uint32_t(raw.size() - cur_.firstVert) / 4;
    if (cur_.quadCount > 0) items.push_back(cur_);
}

void QuadList::append(QuadList& part) {
    const std::uint32_t base = std::uint32_t(raw.size());
    const std::uint32_t instBase = std::uint32_t(inst.size());
    const std::uint32_t fxBase = std::uint32_t(effects.size());
    const std::uint32_t spriteFxBase = std::uint32_t(spriteFx.size() / 4);
    items.reserve(items.size() + part.items.size());
    for (QuadItem it : part.items) {
        it.firstVert += base;
        it.instFirst += instBase;
        if (it.effect) it.effect += fxBase;
        if (it.fxTexels) it.fxFirst += spriteFxBase;
        it.seq = seq_++;  // the part's items keep their order among themselves and come after this list's
        items.push_back(it);
    }
    raw.insert(raw.end(), part.raw.begin(), part.raw.end());
    inst.insert(inst.end(), part.inst.begin(), part.inst.end());
    effects.insert(effects.end(), part.effects.begin(), part.effects.end());
    spriteFx.insert(spriteFx.end(), part.spriteFx.begin(), part.spriteFx.end());
    part.clear();
}

std::size_t QuadList::append_items(const QuadList& src, std::size_t firstItem, std::size_t itemCount,
                                   const float* secondary) {
    const std::size_t first = items.size();
    if (itemCount == 0) return first;
    const std::uint32_t srcFirst = src.items[firstItem].firstVert;
    const QuadItem& last = src.items[firstItem + itemCount - 1];
    const std::uint32_t srcEnd = last.firstVert + last.quadCount * 4;
    const std::uint32_t base = std::uint32_t(raw.size());
    items.reserve(items.size() + itemCount);
    for (std::size_t k = 0; k < itemCount; ++k) {
        QuadItem it = src.items[firstItem + k];
        it.firstVert = base + (it.firstVert - srcFirst);  // the items of a range are contiguous in src.raw
        it.seq = seq_++;
        if (secondary) it.secondary = *secondary;
        if (it.use && it.use->instVec4 > 0) {  // the item's instanced values are copied along
            const float* values = src.inst.data() + it.instFirst;
            it.instFirst = std::uint32_t(inst.size());
            inst.insert(inst.end(), values, values + it.use->instVec4 * 4);
        }
        if (it.effect) {  // the item's effect is copied along
            effects.push_back(src.effects[it.effect - 1]);
            it.effect = std::uint32_t(effects.size());
        }
        if (it.fxTexels) {  // and its SpriteFx row
            const float* row = src.spriteFx.data() + std::size_t(it.fxFirst) * 4;
            it.fxFirst = std::uint32_t(spriteFx.size() / 4);
            spriteFx.insert(spriteFx.end(), row, row + std::size_t(it.fxTexels) * 4);
        }
        items.push_back(it);
    }
    raw.insert(raw.end(), src.raw.begin() + srcFirst, src.raw.begin() + srcEnd);
    return first;
}

void QuadList::add_quads_of(const QuadList& part) {
    if (!open_ || part.raw.size() <= part.cur_.firstVert) return;
    raw.insert(raw.end(), part.raw.begin() + part.cur_.firstVert, part.raw.end());
    cur_.plain = cur_.plain && part.cur_.plain;
}

namespace {

// A list with this many items is sorted as jobs, in chunks of kSortGrain (a sort of fewer takes a few microseconds).
constexpr std::size_t kParallelSortItems = 4096;
constexpr std::size_t kSortGrain = 1024;
// This many vertices (4096 quads, 192 KB) and more are copied into the stream as jobs, kCopyGrain vertices per chunk;
// fewer are copied faster than they are handed out.
constexpr std::size_t kParallelCopyVerts = 16384;
constexpr std::size_t kCopyGrain = 8192;

// A vertex of `it` as the stream holds it: lit items shade every textured / circle / ring / shape quad (shader mode
// + 16), Multiply items use the shader's multiply variant (+ 8), flashing items the flash variant (+ 32, colour in color2;
// shapes and glyphs keep theirs). The steps run in that order, as the flags are the higher bits of the mode.
// The error material (a sprite material that did not build): the tint turns magenta, the alpha stays.
constexpr std::uint32_t kErrorRgb = 0x00FF00FFu;  // 0xAABBGGRR: red and blue

inline bool needs_restream(const QuadItem& it) {
    return it.lit || it.blend == BlendMode::Multiply || it.flash != 0 || (it.use && it.use->error) || it.fxTexels != 0;
}

// `fxRow`: the first texel of the item's SpriteFx row in the table of the frame (0 = none), written to the quads of the modes that read it.
inline Vertex2D stream_vertex(const QuadItem& it, Vertex2D v, std::uint32_t fxRow) {
    if (fxRow != 0 && (int(v.mode) == kModeTextured || int(v.mode) == kModeLit || int(v.mode) == kModeLit + 1))
        v.halfH = float(fxRow);
    // A glyph names its own texel of the row (emit_text wrote it relative to the row's first); an item whose row was dropped has none.
    if (int(v.mode) == kModeGlyph && it.fxTexels != 0) {
        v.halfH = fxRow != 0 && v.halfH != 0.0f ? float(fxRow) + v.halfH : 0.0f;
        // aux and halfW hold what the dropped-row pass of flatten() needs (emit_text); with a row they mean nothing.
        if (fxRow != 0) v.aux = v.halfW = 0.0f;
    }
    if (it.use && it.use->error) v.color = (v.color & 0xFF000000u) | kErrorRgb;
    if (it.lit && (v.mode < float(kModeLit) || v.mode == float(kModeShape))) v.mode += 16.0f;
    if (it.blend == BlendMode::Multiply) v.mode += 8.0f;
    if (it.flash != 0) {
        const int base = int(v.mode) & 7;
        if (base != kModeShape && base != kModeGlyph) {
            v.mode += 32.0f;
            v.color2 = it.flash;
        }
    }
    return v;
}

}  // namespace

void QuadList::flatten(std::vector<Vertex2D>& out, std::vector<QuadBatch>& batches, std::vector<float>* instOut,
                       std::vector<float>* motionOut, SpriteFxStream* fxOut) {
    // seq is unique within a list (and block only refines it) and a NaN secondary key counts as +infinity (order_float), so the order is total:
    // any correct sort gives this one.
    rjobs::stable_sort(
        "render.sort_quads", items,
        [](const QuadItem& a, const QuadItem& b) {
            if (a.layer != b.layer) return a.layer < b.layer;
            const float sa = rjobs::order_float(a.secondary), sb = rjobs::order_float(b.secondary);
            if (sa != sb) return sa > sb;
            if (a.block != b.block) return a.block < b.block;
            return a.seq < b.seq;
        },
        kParallelSortItems, kSortGrain);

    // The SpriteFx rows of the items, into the table of the frame, in item order: the index of each in fxStarts_. A row past the cap is
    // dropped (its item draws without effects), the rest keep theirs: the same rows are dropped whatever the thread count.
    fxStarts_.clear();
    if (fxOut) {
        for (std::size_t i = 0; i < items.size(); ++i) {
            const QuadItem& it = items[i];
            if (it.fxTexels == 0) continue;
            if (fxStarts_.empty()) fxStarts_.assign(items.size(), 0);
            if (fxOut->texels.empty()) fxOut->texels.assign(4, 0.0f);  // texel 0: no row
            const std::size_t at = fxOut->texels.size() / 4;
            if (at + it.fxTexels > fxOut->capTexels) {
                fxOut->clipped = true;
                continue;
            }
            const float* row = spriteFx.data() + std::size_t(it.fxFirst) * 4;
            fxOut->texels.insert(fxOut->texels.end(), row, row + std::size_t(it.fxTexels) * 4);
            fxStarts_[i] = std::uint32_t(at);
        }
    }
    auto fx_row = [&](std::size_t i) { return fxStarts_.empty() ? 0u : fxStarts_[i]; };
    const std::size_t outBase = out.size();

    std::size_t total = 0;
    for (const QuadItem& it : items) total += std::size_t(it.quadCount) * 4;
    const std::size_t base = out.size();
    const rjobs::Split copySplit = rjobs::split(total, kCopyGrain, kParallelCopyVerts);
    if (copySplit.chunks <= 1) {
        // One chunk (a small list, or no worker): appended in order, nothing else allocated.
        for (std::size_t i = 0; i < items.size(); ++i) {
            const QuadItem& it = items[i];
            const Vertex2D* src = raw.data() + it.firstVert;
            const std::size_t n = std::size_t(it.quadCount) * 4;
            if (needs_restream(it)) {
                const std::uint32_t row = fx_row(i);
                for (std::size_t k = 0; k < n; ++k) out.push_back(stream_vertex(it, src[k], row));
            } else {
                out.insert(out.end(), src, src + n);
            }
        }
    } else {
        // Where each item's vertices land in `out` (offsets from `base`), then the copy, by ranges of vertices so one
        // huge item (a big Tilemap) is shared out too. offsets_ is kept from frame to frame.
        offsets_.assign(items.size() + 1, 0);
        for (std::size_t i = 0; i < items.size(); ++i)
            offsets_[i + 1] = offsets_[i] + std::size_t(items[i].quadCount) * 4;
        out.resize(base + total);
        rjobs::run("render.flatten_quads", copySplit, [&](const jobs::Chunk& c) {
            // The item holding vertex c.begin: the last offset <= c.begin (items without quads are never in the list).
            const auto after = std::upper_bound(offsets_.begin(), offsets_.end(), c.begin);
            std::size_t i = std::size_t(after - offsets_.begin()) - 1;
            for (std::size_t v = c.begin; v < c.end; ++i) {
                const QuadItem& it = items[i];
                const std::size_t stop = std::min(c.end, offsets_[i + 1]);
                const Vertex2D* src = raw.data() + it.firstVert + (v - offsets_[i]);
                Vertex2D* dst = out.data() + base + v;
                if (needs_restream(it)) {
                    const std::uint32_t row = fx_row(i);
                    for (std::size_t k = 0, n = stop - v; k < n; ++k) dst[k] = stream_vertex(it, src[k], row);
                } else {
                    std::copy(src, src + (stop - v), dst);
                }
                v = stop;
            }
        });
    }

    // A Text whose row was dropped is drawn with no effects at all: its quads under the glyphs (aux < 0) draw nothing and the quads of
    // the glyphs, grown by the reach of the effects, go back to their glyph's own frame (aux, halfW: the share of the grown quad that is
    // margin, along u and along v), so the atlas neighbours the margin would show are not drawn.
    {
        std::size_t first = outBase;
        for (std::size_t i = 0; i < items.size(); ++i) {
            const QuadItem& it = items[i];
            const std::size_t n = std::size_t(it.quadCount) * 4;
            if (it.fxTexels != 0 && fx_row(i) == 0) {
                for (std::size_t k = first; k + 4 <= first + n; k += 4) {
                    Vertex2D* q = out.data() + k;  // top-left, bottom-left, bottom-right, top-right
                    if (int(q[0].mode) != kModeGlyph) continue;
                    if (q[0].aux < 0.0f) {
                        for (int c = 0; c < 4; ++c) q[c].color &= 0x00FFFFFFu;
                    } else if (q[0].aux > 0.0f || q[0].halfW > 0.0f) {
                        const Vertex2D tl = q[0], bl = q[1], tr = q[3];
                        const float fx = q[0].aux, fy = q[0].halfW;
                        const auto at = [&](float s, float t, Vertex2D& o) {
                            o.x = tl.x + s * (tr.x - tl.x) + t * (bl.x - tl.x);
                            o.y = tl.y + s * (tr.y - tl.y) + t * (bl.y - tl.y);
                            o.z = tl.z + s * (tr.z - tl.z) + t * (bl.z - tl.z);
                            o.u = tl.u + s * (tr.u - tl.u) + t * (bl.u - tl.u);
                            o.v = tl.v + s * (tr.v - tl.v) + t * (bl.v - tl.v);
                        };
                        at(fx, fy, q[0]);
                        at(fx, 1.0f - fy, q[1]);
                        at(1.0f - fx, 1.0f - fy, q[2]);
                        at(1.0f - fx, fy, q[3]);
                    }
                    for (int c = 0; c < 4; ++c) q[c].aux = q[c].halfW = 0.0f;
                }
            }
            first += n;
        }
    }

    if (instOut) {
        // One reserve for the whole list: a reserve per item is exact, does not grow geometrically, and would copy the
        // whole vector again for every item.
        std::size_t instFloats = 0;
        for (const QuadItem& it : items)
            if (it.use && !it.use->error && it.use->instVec4 > 0)
                instFloats += std::size_t(it.quadCount) * 4 * std::size_t(it.use->instVec4) * 4;
        if (instFloats > 0) instOut->reserve(instOut->size() + instFloats);
    }
    if (motionOut)
        motionOut->resize(base * 4,
                          0.0f);  // the vertices an earlier list put in `out` came with their own (or none: zeros)
    std::size_t at = base;        // the first vertex of the item in `out`
    for (const QuadItem& it : items) {
        const std::uint32_t firstQuad = std::uint32_t(at / 4);
        at += std::size_t(it.quadCount) * 4;
        // Additive quads are light that adds up: whatever they cover the history cannot be trusted (they carry no velocity either).
        const float reactive = it.reactive_value();
        if (motionOut) {
            const std::size_t n = std::size_t(it.quadCount) * 4;
            if (!it.turned) {  // every vertex moved as the origin did
                const float row[4] = {it.motion.x, it.motion.y, it.motion.z, reactive};
                for (std::size_t v = 0; v < n; ++v) motionOut->insert(motionOut->end(), row, row + 4);
            } else {  // a rotation or a scale between the two frames: each vertex moved by its own amount (QuadItem::turn)
                const Vertex2D* src = raw.data() + it.firstVert;
                const Vec3 o = it.origin();
                const float* k = it.turn;
                for (std::size_t v = 0; v < n; ++v) {
                    const float dx = src[v].x - o.x, dy = src[v].y - o.y, dz = src[v].z - o.z;
                    const float row[4] = {it.motion.x + k[0] * dx + k[3] * dy + k[6] * dz,
                                          it.motion.y + k[1] * dx + k[4] * dy + k[7] * dz,
                                          it.motion.z + k[2] * dx + k[5] * dy + k[8] * dz, reactive};
                    motionOut->insert(motionOut->end(), row, row + 4);
                }
            }
        }
        const bool plain = it.plain && !it.lit && it.blend != BlendMode::Multiply;
        const bool opaque = it.opaque && it.blend == BlendMode::Alpha;
        // The per-vertex copy of the instanced values of the item (four vertices per quad), appended in batch order:
        // the items of one batch are adjacent, so the values of a batch are contiguous from the first item's.
        const int instVec4 = it.use && !it.use->error && instOut ? it.use->instVec4 : 0;
        const std::size_t instStart = instOut ? instOut->size() : 0;
        if (instVec4 > 0) {
            const std::size_t floats = std::size_t(instVec4) * 4;
            const float* values = inst.data() + it.instFirst;
            for (std::size_t v = 0, n = std::size_t(it.quadCount) * 4; v < n; ++v)
                instOut->insert(instOut->end(), values, values + floats);
        }
        // Textures packed into one atlas share its GPU image, so their quads batch together.
        // Lit quads also need the same normal map, and (their uv transform depends on it) the same texture object.
        if (!batches.empty() && batches.back().tex->gpu_view().id == it.tex->gpu_view().id &&
            batches.back().smp == it.smp && batches.back().blend == it.blend && batches.back().clip == it.clip &&
            batches.back().lit == it.lit &&
            (!it.lit || (batches.back().tex == it.tex && batches.back().normal == it.normal)) &&
            batches.back().opaque == opaque && batches.back().use == it.use && batches.back().instances == 0 &&
            batches.back().fx == it.fx &&  // M74: emission, light layers and rim light make batches of their own
            (!it.fx.needs_full_program() ||
             batches.back().tex == it.tex) &&  // their uv transforms depend on the texture object
            it.instances == 0 &&               // a draw from buffers is one quad drawn N times: alone
            batches.back().effect == 0 &&
            it.effect == 0 &&  // an effect reads the picture drawn so far: alone
            batches.back().firstQuad + batches.back().quadCount == firstQuad) {
            batches.back().quadCount += it.quadCount;
            batches.back().plain = batches.back().plain && plain;
            batches.back().reactive = batches.back().reactive || reactive > 0.0f;
        } else {
            batches.push_back({firstQuad, it.quadCount, it.tex, it.smp, it.blend, it.clip, it.lit, it.instances,
                               it.normal, plain, opaque, it.effect, it.use, instStart, it.fx, reactive > 0.0f});
        }
    }
}

void QuadEmitter::rect(float x0, float y0, float x1, float y1, float u0, float v0, float u1, float v1) const {
    rect_uv(x0, y0, x1, y1, {{u0, v0}, {u0, v1}, {u1, v1}, {u1, v0}});
}

void QuadEmitter::rect_uv(float x0, float y0, float x1, float y1, const Vec2 (&uv)[4]) const {
    auto v = [&](float x, float y, Vec2 t) {
        Vec3 p = xf(x, y);
        Vertex2D out{p.x, p.y, p.z, t.x, t.y, color, mode, aux};
        out.halfH = fxRow;
        out.halfW = halfW;
        return out;
    };
    list.quad(v(x0, y1, uv[0]), v(x0, y0, uv[1]), v(x1, y0, uv[2]), v(x1, y1, uv[3]));
}

}  // namespace fa::render
