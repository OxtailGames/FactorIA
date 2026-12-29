// The tessellation of fa::toolui::DrawList (fa/toolui/draw_list.h). Coordinates are framebuffer pixels until the vertex is
// written, which divides them by the scale.
#include "fa/toolui/draw_list.h"

#include <algorithm>
#include <cmath>
#include <limits>

namespace fa::toolui {

namespace {

constexpr float kHalfFringe = 0.5f;  // half the width of the antialiasing fringe, in pixels
constexpr float kArcTolerance = 0.1f;
constexpr std::size_t kSectionsPerRun = 8000;  // of a stroke: 32,000 vertices, under kMaxCommandVertices
constexpr float kPiF = 3.14159265358979323846f;

bool in_range(float v) { return std::isfinite(v) && std::fabs(v) <= DrawList::kMaxCoordinate; }
bool in_range(Vec2 p) { return in_range(p.x) && in_range(p.y); }
bool in_range(const Rect& r) { return in_range(r.x) && in_range(r.y) && in_range(r.w) && in_range(r.h); }
bool finite(const Color& c) {
    return std::isfinite(c.r) && std::isfinite(c.g) && std::isfinite(c.b) && std::isfinite(c.a);
}
bool whole(float v) { return std::fabs(v - std::round(v)) < 1e-3f; }
bool whole(const Rect& r) { return whole(r.x) && whole(r.y) && whole(r.x + r.w) && whole(r.y + r.h); }

std::uint32_t with_alpha(std::uint32_t color, float factor) {
    const float a = float(color >> 24) * std::clamp(factor, 0.0f, 1.0f);
    return (color & 0x00FFFFFFu) | (std::uint32_t(a + 0.5f) << 24);
}
bool transparent(std::uint32_t color) { return (color >> 24) == 0; }

Rect inflate(const Rect& r, float d) { return {r.x - d, r.y - d, r.w + 2 * d, r.h + 2 * d}; }

// The radius a corner of radius `r` has on an outline `d` pixels outside (negative: inside). A sharp corner stays sharp.
float offset_radius(float r, float d) { return r > 0.0f ? std::max(r + d, 0.0f) : 0.0f; }
Radii offset_radii(const Radii& r, float d) {
    return {offset_radius(r.topLeft, d), offset_radius(r.topRight, d), offset_radius(r.bottomRight, d),
            offset_radius(r.bottomLeft, d)};
}

// Segments of an arc of `sweep` radians so that no chord is more than kArcTolerance pixels from the circle.
int arc_segments(float radius, float sweep, int most) {
    const float r = std::max(radius, kArcTolerance);
    const float step = 2.0f * std::acos(1.0f - kArcTolerance / r);
    const float n = std::ceil(std::fabs(sweep) / std::max(step, 1e-3f));
    return int(std::clamp(n, 1.0f, float(most)));
}

struct Corners {
    int n[4] = {0, 0, 0, 0};  // segments of the top left, top right, bottom right and bottom left corner
    std::size_t points() const { return std::size_t(n[0] + n[1] + n[2] + n[3] + 4); }
};

Corners corners_for(const Radii& r) {
    const float radius[4] = {r.topLeft, r.topRight, r.bottomRight, r.bottomLeft};
    Corners c;
    for (int i = 0; i < 4; ++i) c.n[i] = radius[i] > 0.0f ? arc_segments(radius[i], kPiF * 0.5f, 64) : 0;
    return c;
}

// The outline of a rounded rectangle, clockwise on screen from the left end of the top left corner. The number of points
// depends only on `c`, so the outlines of one shape match point for point.
void rounded_path(const Rect& r, const Radii& radii, const Corners& c, std::vector<Vec2>& out) {
    out.clear();
    const float radius[4] = {radii.topLeft, radii.topRight, radii.bottomRight, radii.bottomLeft};
    const Vec2 corner[4] = {{r.x, r.y}, {r.x + r.w, r.y}, {r.x + r.w, r.y + r.h}, {r.x, r.y + r.h}};
    const Vec2 inward[4] = {{1, 1}, {-1, 1}, {-1, -1}, {1, -1}};
    const float start[4] = {kPiF, kPiF * 1.5f, 0.0f, kPiF * 0.5f};
    for (int i = 0; i < 4; ++i) {
        const Vec2 center = corner[i] + inward[i] * radius[i];
        for (int k = 0; k <= c.n[i]; ++k) {
            const float a = start[i] + (c.n[i] ? float(k) / float(c.n[i]) : 0.0f) * kPiF * 0.5f;
            out.emplace_back(c.n[i] ? center + Vec2(std::cos(a), std::sin(a)) * radius[i] : corner[i]);
        }
    }
}

// The radii that fit a rectangle, all scaled by the same factor. False when one is not a finite number.
bool fit_radii(const Rect& r, Radii& radii) {
    float* each[4] = {&radii.topLeft, &radii.topRight, &radii.bottomRight, &radii.bottomLeft};
    for (float* v : each) {
        if (!std::isfinite(*v)) return false;
        *v = std::clamp(*v, 0.0f, DrawList::kMaxCoordinate);
    }
    float factor = 1.0f;
    const auto limit = [&](float sum, float room) {
        if (sum > room && sum > 0.0f) factor = std::min(factor, room / sum);
    };
    limit(radii.topLeft + radii.topRight, r.w);
    limit(radii.bottomLeft + radii.bottomRight, r.w);
    limit(radii.topLeft + radii.bottomLeft, r.h);
    limit(radii.topRight + radii.bottomRight, r.h);
    for (float* v : each) *v *= factor;
    return true;
}

bool sharp(const Radii& r) {
    return r.topLeft < 0.5f && r.topRight < 0.5f && r.bottomRight < 0.5f && r.bottomLeft < 0.5f;
}

float turn(Vec2 a, Vec2 b) { return a.x * b.y - a.y * b.x; }

// Twice the signed area: positive when the outline runs clockwise on screen (y down).
float doubled_area(const std::vector<Vec2>& p) {
    float sum = 0.0f;
    for (std::size_t i = 0; i < p.size(); ++i) sum += turn(p[i] - p[0], p[(i + 1) % p.size()] - p[0]);
    return sum;
}

// The unit normal to the left of the walk from a to b on screen (outwards for a clockwise outline).
Vec2 normal_of(Vec2 a, Vec2 b) {
    const Vec2 d = b - a;
    const float len = std::sqrt(d.x * d.x + d.y * d.y);
    return len > 0.0f ? Vec2(d.y / len, -d.x / len) : Vec2(0, 0);
}

// The vector that keeps both edges of a joint at distance 1 (at most 4 long, so a sharp turn does not spike).
Vec2 miter(Vec2 n0, Vec2 n1) {
    const Vec2 avg = (n0 + n1) * 0.5f;
    const float d2 = avg.x * avg.x + avg.y * avg.y;
    return d2 > 1e-6f ? avg * std::min(1.0f / d2, 16.0f) : n0;
}

// `points` into `out` without points on top of their neighbour. False when one is not usable.
bool clean_path(std::span<const Vec2> points, bool closed, std::vector<Vec2>& out) {
    out.clear();
    for (const Vec2& p : points) {
        if (!in_range(p)) return false;
        if (!out.empty()) {
            const Vec2 d = p - out.back();
            if (d.x * d.x + d.y * d.y < 1e-4f) continue;
        }
        out.push_back(p);
    }
    if (closed && out.size() > 1) {
        const Vec2 d = out.back() - out.front();
        if (d.x * d.x + d.y * d.y < 1e-4f) out.pop_back();
    }
    return true;
}

void bounds(const std::vector<Vec2>& p, Vec2& lo, Vec2& hi) {
    lo = hi = p.empty() ? Vec2() : p[0];
    for (const Vec2& v : p) {
        lo = {std::min(lo.x, v.x), std::min(lo.y, v.y)};
        hi = {std::max(hi.x, v.x), std::max(hi.y, v.y)};
    }
}

// A display size that the painter turns back into `pixels` window pixels (it truncates size * scale).
float display_size(int pixels, float scale) {
    float size = float(pixels) / scale;
    while (int(size * scale) < pixels) size = std::nextafter(size, std::numeric_limits<float>::max());
    return size;
}

}  // namespace

void DrawList::begin(const DrawSize& window, const WhiteTexel& white) {
    size_.width = std::clamp(window.width, 0, int(kMaxCoordinate));
    size_.height = std::clamp(window.height, 0, int(kMaxCoordinate));
    size_.scale = std::isfinite(window.scale) && window.scale >= 0.25f && window.scale <= 16.0f ? window.scale : 1.0f;
    white_ = white;
    layer_ = Layer::Content;
    for (LayerData& l : layers_) {
        l.vertices.clear();
        l.indices.clear();
        l.commands.clear();
        l.clips.assign(1, ClipBox{0, 0, size_.width, size_.height});
        l.lastClip = {};
        l.firstVertex = 0;
        l.lastPage = -1;
        l.paged.clear();
    }
    totalVertices_ = 0;
    dropped_ = 0;
}

void DrawList::push_clip(const Rect& r) {
    LayerData& l = current();
    if (l.clips.empty()) l.clips.emplace_back();  // before begin(): nothing is visible
    const ClipBox outer = l.clips.back();
    ClipBox box{outer.x0, outer.y0, outer.x0, outer.y0};
    if (std::isfinite(r.x) && std::isfinite(r.y) && std::isfinite(r.w) && std::isfinite(r.h)) {
        const auto pixel = [](float v, int lo, int hi) {
            return int(std::clamp(std::floor(v + 0.5f), float(lo), float(hi)));
        };
        box.x0 = pixel(r.x, outer.x0, outer.x1);
        box.y0 = pixel(r.y, outer.y0, outer.y1);
        box.x1 = pixel(r.x + r.w, box.x0, outer.x1);
        box.y1 = pixel(r.y + r.h, box.y0, outer.y1);
    } else {
        drop();  // the clip is empty: what is drawn inside does not show, and dropped() says something is wrong
    }
    l.clips.push_back(box);
}

void DrawList::pop_clip() {
    LayerData& l = current();
    if (l.clips.size() > 1) l.clips.pop_back();
}

Rect DrawList::clip() const {
    if (at(layer_).clips.empty() || top().empty()) return {};
    const ClipBox& c = top();
    return {float(c.x0), float(c.y0), float(c.x1 - c.x0), float(c.y1 - c.y0)};
}

bool DrawList::visible(const Rect& r) const {
    return in_range(r) && r.w > 0 && r.h > 0 && overlaps_clip(r.x, r.y, r.x + r.w, r.y + r.h);
}

bool DrawList::overlaps_clip(float x0, float y0, float x1, float y1) const {
    if (at(layer_).clips.empty()) return false;
    const ClipBox& c = top();
    return !c.empty() && x1 > float(c.x0) && x0 < float(c.x1) && y1 > float(c.y0) && y0 < float(c.y1);
}

bool DrawList::reserve(std::uint32_t view, bool nearest, std::size_t vertexRoom, std::size_t indexRoom, Span& out,
                       int page) {
    LayerData& l = current();
    if (l.clips.empty() || top().empty()) return false;
    if (vertexRoom > kMaxCommandVertices || totalVertices_ + vertexRoom > kMaxVertices) {
        drop();
        return false;
    }
    const ClipBox& box = top();
    const float inverse = 1.0f / size_.scale;
    if (l.commands.empty() || l.lastPage != page || (page < 0 && l.commands.back().view != view) ||
        l.commands.back().nearest != nearest || !(l.lastClip == box) ||
        l.vertices.size() - l.firstVertex + vertexRoom > kMaxCommandVertices) {
        render::UiDrawCommand c;
        c.view = view;
        c.nearest = nearest;
        // The painter truncates min * scale and (max - min) * scale: a quarter and a half of a pixel keep both exact.
        c.clipMinX = (float(box.x0) + 0.25f) * inverse;
        c.clipMinY = (float(box.y0) + 0.25f) * inverse;
        c.clipMaxX = (float(box.x1) + 0.5f) * inverse;
        c.clipMaxY = (float(box.y1) + 0.5f) * inverse;
        c.indexOffset = std::uint32_t(l.indices.size());
        c.vertexOffset = std::uint32_t(l.vertices.size());
        if (page >= 0) l.paged.push_back({l.commands.size(), page});
        l.commands.push_back(c);
        l.lastPage = page;
        l.lastClip = box;
        l.firstVertex = l.vertices.size();
    }
    const std::size_t v = l.vertices.size();
    const std::size_t i = l.indices.size();
    l.vertices.resize(v + vertexRoom);
    l.indices.resize(i + indexRoom);
    l.commands.back().indexCount += std::uint32_t(indexRoom);
    totalVertices_ += vertexRoom;
    out.v = l.vertices.data() + v;
    out.i = l.indices.data() + i;
    out.base = std::uint16_t(v - l.firstVertex);
    out.inverse = inverse;
    return true;
}

namespace {

// Vertex `k` of a span, at `p` in pixels.
template <class Span>
void put(const Span& s, std::size_t k, Vec2 p, Vec2 uv, std::uint32_t color) {
    s.v[k] = render::UiVertex{p.x * s.inverse, p.y * s.inverse, uv.x, uv.y, color};
}

// Two triangles over the vertices a, b, c, d (in order around) of a span, written at indices [n, n + 6).
template <class Span>
void quad_indices(const Span& s, std::size_t n, std::size_t a, std::size_t b, std::size_t c, std::size_t d) {
    const std::size_t corner[6] = {a, b, c, a, c, d};
    for (std::size_t k = 0; k < 6; ++k) s.i[n + k] = std::uint16_t(s.base + corner[k]);
}

}  // namespace

// A convex inner outline filled with `color`, and the fringe from it to the matching outer outline, which fades out.
void DrawList::fill_path(std::span<const Vec2> inner, std::span<const Vec2> outer, std::uint32_t color) {
    const std::size_t n = inner.size();
    if (n < 3 || outer.size() != n) return;
    Span s;
    if (!reserve(white_.view, false, 2 * n, (n - 2) * 3 + n * 6, s)) return;
    const Vec2 uv(white_.u, white_.v);
    const std::uint32_t clear = color & 0x00FFFFFFu;
    for (std::size_t k = 0; k < n; ++k) {
        put(s, k, inner[k], uv, color);
        put(s, n + k, outer[k], uv, clear);
    }
    std::size_t cursor = 0;
    for (std::size_t k = 2; k < n; ++k) {
        s.i[cursor++] = s.base;
        s.i[cursor++] = std::uint16_t(s.base + k - 1);
        s.i[cursor++] = std::uint16_t(s.base + k);
    }
    for (std::size_t k = 0; k < n; ++k, cursor += 6) {
        const std::size_t next = (k + 1) % n;
        quad_indices(s, cursor, k, n + k, n + next, next);
    }
}

// Bands between consecutive outlines of equal length, each with its colour; `fillFirst` also fills the first (convex) one.
void DrawList::ring(std::span<const std::span<const Vec2>> paths, std::span<const std::uint32_t> colors,
                    bool fillFirst) {
    const std::size_t count = paths.size();
    if (count < 2 || colors.size() != count) return;
    const std::size_t n = paths[0].size();
    if (n < 3) return;
    const std::size_t fan = fillFirst ? (n - 2) * 3 : 0;
    Span s;
    if (!reserve(white_.view, false, count * n, fan + (count - 1) * n * 6, s)) return;
    const Vec2 uv(white_.u, white_.v);
    for (std::size_t p = 0; p < count; ++p)
        for (std::size_t k = 0; k < n; ++k) put(s, p * n + k, paths[p][k], uv, colors[p]);
    std::size_t cursor = 0;
    if (fillFirst) {
        for (std::size_t k = 2; k < n; ++k) {
            s.i[cursor++] = s.base;
            s.i[cursor++] = std::uint16_t(s.base + k - 1);
            s.i[cursor++] = std::uint16_t(s.base + k);
        }
    }
    for (std::size_t p = 0; p + 1 < count; ++p) {
        for (std::size_t k = 0; k < n; ++k, cursor += 6) {
            const std::size_t next = (k + 1) % n;
            quad_indices(s, cursor, p * n + k, (p + 1) * n + k, (p + 1) * n + next, p * n + next);
        }
    }
}

void DrawList::rect(const Rect& r, Color color) {
    if (!in_range(r) || !finite(color)) return drop();
    if (r.w <= 0 || r.h <= 0) return;
    std::uint32_t packed = color.to_rgba8();
    if (transparent(packed) || !overlaps_clip(r.x - 1, r.y - 1, r.x + r.w + 1, r.y + r.h + 1)) return;
    if (whole(r)) {
        const float x0 = std::round(r.x), y0 = std::round(r.y);
        const float x1 = std::round(r.x + r.w), y1 = std::round(r.y + r.h);
        if (x1 <= x0 || y1 <= y0) return;
        Span s;
        if (!reserve(white_.view, false, 4, 6, s)) return;
        const Vec2 uv(white_.u, white_.v);
        put(s, 0, {x0, y0}, uv, packed);
        put(s, 1, {x1, y0}, uv, packed);
        put(s, 2, {x1, y1}, uv, packed);
        put(s, 3, {x0, y1}, uv, packed);
        quad_indices(s, 0, 0, 1, 2, 3);
        return;
    }
    // Thinner than a pixel: a pixel wide and as faint as it is thin.
    Rect box = r;
    if (box.w < 1.0f) {
        packed = with_alpha(packed, box.w);
        box.x -= (1.0f - box.w) * 0.5f;
        box.w = 1.0f;
    }
    if (box.h < 1.0f) {
        packed = with_alpha(packed, box.h);
        box.y -= (1.0f - box.h) * 0.5f;
        box.h = 1.0f;
    }
    const Corners c;
    rounded_path(inflate(box, -kHalfFringe), Radii(), c, inner_);
    rounded_path(inflate(box, kHalfFringe), Radii(), c, outer_);
    fill_path(inner_, outer_, packed);
}

void DrawList::rounded_rect(const Rect& r, const Radii& radii, Color color) {
    if (!in_range(r) || !finite(color)) return drop();
    if (r.w <= 0 || r.h <= 0) return;
    Radii fitted = radii;
    if (!fit_radii(r, fitted)) return drop();
    if (sharp(fitted) || r.w < 1.0f || r.h < 1.0f) return rect(r, color);
    const std::uint32_t packed = color.to_rgba8();
    if (transparent(packed) || !overlaps_clip(r.x - 1, r.y - 1, r.x + r.w + 1, r.y + r.h + 1)) return;
    const Corners c = corners_for(fitted);
    rounded_path(inflate(r, -kHalfFringe), offset_radii(fitted, -kHalfFringe), c, inner_);
    rounded_path(inflate(r, kHalfFringe), offset_radii(fitted, kHalfFringe), c, outer_);
    fill_path(inner_, outer_, packed);
}

void DrawList::circle(Vec2 center, float radius, Color color) {
    if (!in_range(center) || !in_range(radius)) return drop();
    if (radius <= 0) return;
    rounded_rect({center.x - radius, center.y - radius, 2 * radius, 2 * radius}, Radii(radius), color);
}

void DrawList::border(const Rect& r, const Radii& radii, Color color, float width) {
    if (!in_range(r) || !finite(color) || !in_range(width)) return drop();
    if (r.w <= 0 || r.h <= 0 || width <= 0) return;
    Radii fitted = radii;
    if (!fit_radii(r, fitted)) return drop();
    std::uint32_t packed = color.to_rgba8();
    if (width < 1.0f) {
        packed = with_alpha(packed, width);
        color.a *= width;
        width = 1.0f;
    }
    if (2 * width >= std::min(r.w, r.h)) return rounded_rect(r, fitted, color);
    if (transparent(packed) || !overlaps_clip(r.x - 1, r.y - 1, r.x + r.w + 1, r.y + r.h + 1)) return;
    if (sharp(fitted) && whole(r) && whole(width)) {
        const float x0 = std::round(r.x), y0 = std::round(r.y);
        const float x1 = std::round(r.x + r.w), y1 = std::round(r.y + r.h);
        const float t = std::round(width);
        const Rect side[4] = {{x0, y0, x1 - x0, t},
                              {x0, y1 - t, x1 - x0, t},
                              {x0, y0 + t, t, y1 - y0 - 2 * t},
                              {x1 - t, y0 + t, t, y1 - y0 - 2 * t}};
        Span s;
        if (!reserve(white_.view, false, 16, 24, s)) return;
        const Vec2 uv(white_.u, white_.v);
        for (std::size_t k = 0; k < 4; ++k) {
            const Rect& q = side[k];
            put(s, k * 4 + 0, {q.x, q.y}, uv, packed);
            put(s, k * 4 + 1, {q.x + q.w, q.y}, uv, packed);
            put(s, k * 4 + 2, {q.x + q.w, q.y + q.h}, uv, packed);
            put(s, k * 4 + 3, {q.x, q.y + q.h}, uv, packed);
            quad_indices(s, k * 6, k * 4, k * 4 + 1, k * 4 + 2, k * 4 + 3);
        }
        return;
    }
    // From outside to inside: the outer fringe, the line, the inner fringe.
    const Corners c = corners_for(fitted);
    const Rect hole = inflate(r, -width);
    const Radii holeRadii{std::max(fitted.topLeft - width, 0.0f), std::max(fitted.topRight - width, 0.0f),
                          std::max(fitted.bottomRight - width, 0.0f), std::max(fitted.bottomLeft - width, 0.0f)};
    rounded_path(inflate(r, kHalfFringe), offset_radii(fitted, kHalfFringe), c, ringA_);
    rounded_path(inflate(r, -kHalfFringe), offset_radii(fitted, -kHalfFringe), c, ringB_);
    rounded_path(inflate(hole, kHalfFringe), offset_radii(holeRadii, kHalfFringe), c, ringC_);
    rounded_path(inflate(hole, -kHalfFringe), offset_radii(holeRadii, -kHalfFringe), c, ringD_);
    const std::span<const Vec2> paths[4] = {ringA_, ringB_, ringC_, ringD_};
    const std::uint32_t clear = packed & 0x00FFFFFFu;
    const std::uint32_t colors[4] = {clear, packed, packed, clear};
    ring(paths, colors, false);
}

void DrawList::shadow(const Rect& r, const Radii& radii, float blur, Vec2 offset, Color color) {
    if (!in_range(r) || !finite(color) || !in_range(blur) || !in_range(offset)) return drop();
    if (r.w <= 0 || r.h <= 0 || blur <= 0) return;
    Radii fitted = radii;
    if (!fit_radii(r, fitted)) return drop();
    blur = std::clamp(blur, 1.0f, 256.0f);
    const Rect box{r.x + offset.x, r.y + offset.y, r.w, r.h};
    const std::uint32_t packed = color.to_rgba8();
    const float half = blur * 0.5f;
    if (transparent(packed) || !overlaps_clip(box.x - half, box.y - half, box.x + box.w + half, box.y + box.h + half))
        return;
    // Outlines from half a blur inside the box to half a blur outside, fading with a smooth step. Outside, sharp corners
    // round off as a real shadow does.
    constexpr int kRings = kShadowRings;
    const float inside = std::min(half, std::min(box.w, box.h) * 0.5f);
    const Radii widest{fitted.topLeft + half, fitted.topRight + half, fitted.bottomRight + half,
                       fitted.bottomLeft + half};
    const Corners c = corners_for(widest);
    std::array<std::span<const Vec2>, kRings> paths;
    std::array<std::uint32_t, kRings> colors{};
    for (int k = 0; k < kRings; ++k) {
        const float t = float(k) / float(kRings - 1);
        const float d = -inside + t * (inside + half);
        const Radii rr{std::max(fitted.topLeft + d, 0.0f), std::max(fitted.topRight + d, 0.0f),
                       std::max(fitted.bottomRight + d, 0.0f), std::max(fitted.bottomLeft + d, 0.0f)};
        rounded_path(inflate(box, d), rr, c, shadowRings_[std::size_t(k)]);
        paths[std::size_t(k)] = shadowRings_[std::size_t(k)];
        colors[std::size_t(k)] = with_alpha(packed, 1.0f - t * t * (3.0f - 2.0f * t));
    }
    ring(paths, colors, true);
}

void DrawList::line(Vec2 a, Vec2 b, Color color, float width) {
    const Vec2 points[2] = {a, b};
    polyline(points, color, width, false);
}

void DrawList::polyline(std::span<const Vec2> points, Color color, float width, bool closed) {
    if (points.size() > kMaxPathPoints || !finite(color) || !in_range(width)) return drop();
    if (width <= 0) return;
    if (!clean_path(points, closed, path_)) return drop();
    stroke(path_, color.to_rgba8(), width, closed);
}

void DrawList::segments(std::span<const Vec2> ends, Vec2 offset, Color color, float width) {
    if (!finite(color) || !in_range(width) || !in_range(offset)) return drop();
    if (width <= 0) return;
    std::uint32_t packed = color.to_rgba8();
    if (width < 1.0f) {
        packed = with_alpha(packed, width);
        width = 1.0f;
    }
    if (transparent(packed) || at(layer_).clips.empty() || top().empty()) return;
    const float core = std::max(width * 0.5f - kHalfFringe, 0.0f);
    const float outer = width * 0.5f + kHalfFringe;
    const float x0 = float(top().x0) - outer, y0 = float(top().y0) - outer;
    const float x1 = float(top().x1) + outer, y1 = float(top().y1) + outer;
    const Vec2 uv(white_.u, white_.v);
    const std::uint32_t clear = packed & 0x00FFFFFFu;
    constexpr std::size_t kPerRun = 2000;  // 16,000 vertices: under kMaxCommandVertices
    std::array<Vec2, 2 * kPerRun> seen;
    std::size_t count = 0;
    const std::size_t total = ends.size() / 2;
    for (std::size_t k = 0; k < total; ++k) {
        const Vec2 a = ends[2 * k] + offset, b = ends[2 * k + 1] + offset;
        const bool finiteEnds = in_range(a) && in_range(b);
        // Out of the clip on one side (or not a place): nothing of it can be seen.
        const bool out = !finiteEnds || (a.x < x0 && b.x < x0) || (a.x > x1 && b.x > x1) || (a.y < y0 && b.y < y0) ||
                         (a.y > y1 && b.y > y1) || (a.x == b.x && a.y == b.y);
        if (!out) {
            seen[2 * count] = a;
            seen[2 * count + 1] = b;
            ++count;
        }
        if (count == 0 || (count < kPerRun && k + 1 < total)) continue;
        Span s;
        if (!reserve(white_.view, false, count * 8, count * 18, s)) return;
        for (std::size_t n = 0; n < count; ++n) {
            const Vec2 p = seen[2 * n], q = seen[2 * n + 1];
            const Vec2 m = normal_of(p, q);
            for (std::size_t end = 0; end < 2; ++end) {
                const Vec2 c = end == 0 ? p : q;
                put(s, n * 8 + end * 4 + 0, c - m * outer, uv, clear);
                put(s, n * 8 + end * 4 + 1, c - m * core, uv, packed);
                put(s, n * 8 + end * 4 + 2, c + m * core, uv, packed);
                put(s, n * 8 + end * 4 + 3, c + m * outer, uv, clear);
            }
            for (std::size_t band = 0; band < 3; ++band) {
                const std::size_t v = n * 8 + band;
                quad_indices(s, n * 18 + band * 6, v, v + 1, v + 5, v + 4);
            }
        }
        count = 0;
    }
}

void DrawList::triangles(std::span<const Vec2> corners, Vec2 offset, Color color) {
    if (!finite(color) || !in_range(offset)) return drop();
    const std::uint32_t packed = color.to_rgba8();
    if (transparent(packed) || at(layer_).clips.empty() || top().empty()) return;
    const Vec2 uv(white_.u, white_.v);
    constexpr std::size_t kPerRun = 1000;  // on the stack, and far under kMaxCommandVertices
    std::array<Vec2, 3 * kPerRun> seen;
    std::size_t count = 0;
    const std::size_t total = corners.size() / 3;
    for (std::size_t k = 0; k < total; ++k) {
        const Vec2 a = corners[3 * k] + offset, b = corners[3 * k + 1] + offset, c = corners[3 * k + 2] + offset;
        if (in_range(a) && in_range(b) && in_range(c) &&
            overlaps_clip(std::min({a.x, b.x, c.x}), std::min({a.y, b.y, c.y}), std::max({a.x, b.x, c.x}),
                          std::max({a.y, b.y, c.y}))) {
            seen[3 * count] = a;
            seen[3 * count + 1] = b;
            seen[3 * count + 2] = c;
            ++count;
        }
        if (count == 0 || (count < kPerRun && k + 1 < total)) continue;
        Span s;
        if (!reserve(white_.view, false, count * 3, count * 3, s)) return;
        for (std::size_t n = 0; n < count * 3; ++n) {
            put(s, n, seen[n], uv, packed);
            s.i[n] = std::uint16_t(s.base + n);
        }
        count = 0;
    }
}

void DrawList::cubic(Vec2 p0, Vec2 p1, Vec2 p2, Vec2 p3, Color color, float width) {
    if (!in_range(p0) || !in_range(p1) || !in_range(p2) || !in_range(p3) || !finite(color) || !in_range(width))
        return drop();
    if (width <= 0) return;
    // Wang's bound: this many segments stay within a quarter of a pixel of the curve.
    const Vec2 a = p0 - p1 * 2.0f + p2;
    const Vec2 b = p1 - p2 * 2.0f + p3;
    const float m = std::sqrt(std::max(a.x * a.x + a.y * a.y, b.x * b.x + b.y * b.y));
    const int n = int(std::clamp(std::ceil(std::sqrt(3.0f * m)), 1.0f, 256.0f));
    std::vector<Vec2>& out = inner_;
    out.clear();
    for (int k = 0; k <= n; ++k) {
        const float t = float(k) / float(n);
        const float u = 1.0f - t;
        out.push_back(p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t));
    }
    if (!clean_path(out, false, path_)) return drop();
    stroke(path_, color.to_rgba8(), width, false);
}

void DrawList::arc(Vec2 center, float radius, float from, float to, Color color, float width) {
    if (!in_range(center) || !in_range(radius) || !std::isfinite(from) || !std::isfinite(to) || !finite(color) ||
        !in_range(width))
        return drop();
    if (radius <= 0 || width <= 0) return;
    float sweep = to - from;
    const bool whole_circle = std::fabs(sweep) >= 2 * kPiF - 1e-4f;
    if (whole_circle) sweep = 2 * kPiF;
    const int n = arc_segments(radius, sweep, 512);
    std::vector<Vec2>& out = inner_;
    out.clear();
    for (int k = 0; k <= n; ++k) {
        const float a = from + sweep * float(k) / float(n);
        out.push_back(center + Vec2(std::cos(a), std::sin(a)) * radius);
    }
    if (whole_circle) out.pop_back();
    if (!clean_path(out, whole_circle, path_)) return drop();
    stroke(path_, color.to_rgba8(), width, whole_circle);
}

void DrawList::stroke(std::vector<Vec2>& points, std::uint32_t color, float width, bool closed) {
    if (points.size() < 2) return;
    if (points.size() < 3) closed = false;
    if (width < 1.0f) {
        color = with_alpha(color, width);
        width = 1.0f;
    }
    Vec2 lo, hi;
    bounds(points, lo, hi);
    const float reach = 4.0f * (width * 0.5f + kHalfFringe);  // the longest miter
    if (transparent(color) || !overlaps_clip(lo.x - reach, lo.y - reach, hi.x + reach, hi.y + reach)) return;

    // The cross sections of the stroke: a point, the vector across it and whether it is inked (a fringe end is not).
    const std::size_t n = points.size();
    sectionPoints_.clear();  // the positions of the sections
    sectionAcross_.clear();
    if (closed) {
        for (std::size_t k = 0; k <= n; ++k) {
            const Vec2 p = points[k % n];
            sectionPoints_.push_back(p);
            sectionAcross_.push_back(miter(normal_of(points[(k + n - 1) % n], p), normal_of(p, points[(k + 1) % n])));
        }
    } else {
        const auto end_fringe = [](Vec2 a, Vec2 b) {  // half a pixel along a->b, or half the segment if shorter
            const Vec2 d = b - a;
            const float len = std::sqrt(d.x * d.x + d.y * d.y);
            return d * (std::min(kHalfFringe, len * 0.5f) / len);
        };
        const Vec2 head = end_fringe(points[0], points[1]);
        const Vec2 tail = end_fringe(points[n - 2], points[n - 1]);
        const Vec2 firstNormal = normal_of(points[0], points[1]);
        const Vec2 lastNormal = normal_of(points[n - 2], points[n - 1]);
        sectionPoints_.push_back(points[0] - head);
        sectionAcross_.push_back(firstNormal);
        sectionPoints_.push_back(points[0] + head);
        sectionAcross_.push_back(firstNormal);
        for (std::size_t k = 1; k + 1 < n; ++k) {
            sectionPoints_.push_back(points[k]);
            sectionAcross_.push_back(miter(normal_of(points[k - 1], points[k]), normal_of(points[k], points[k + 1])));
        }
        sectionPoints_.push_back(points[n - 1] - tail);
        sectionAcross_.push_back(lastNormal);
        sectionPoints_.push_back(points[n - 1] + tail);
        sectionAcross_.push_back(lastNormal);
    }
    const std::size_t sections = sectionPoints_.size();
    for (std::size_t first = 0; first + 1 < sections; first += kSectionsPerRun - 1)
        stroke_run(first, std::min(kSectionsPerRun, sections - first), color, width, closed);
}

void DrawList::stroke_run(std::size_t first, std::size_t count, std::uint32_t color, float width, bool closed) {
    if (count < 2) return;
    Span s;
    if (!reserve(white_.view, false, count * 4, (count - 1) * 18, s)) return;
    const float core = std::max(width * 0.5f - kHalfFringe, 0.0f);
    const float outer = width * 0.5f + kHalfFringe;
    const Vec2 uv(white_.u, white_.v);
    const std::uint32_t clear = color & 0x00FFFFFFu;
    const std::size_t sections = sectionPoints_.size();
    for (std::size_t k = 0; k < count; ++k) {
        const std::size_t section = first + k;
        const bool inked = closed || (section != 0 && section + 1 != sections);
        const Vec2 p = sectionPoints_[section];
        const Vec2 m = sectionAcross_[section];
        put(s, k * 4 + 0, p - m * outer, uv, clear);
        put(s, k * 4 + 1, p - m * core, uv, inked ? color : clear);
        put(s, k * 4 + 2, p + m * core, uv, inked ? color : clear);
        put(s, k * 4 + 3, p + m * outer, uv, clear);
    }
    for (std::size_t k = 0; k + 1 < count; ++k) {
        for (std::size_t band = 0; band < 3; ++band) {
            const std::size_t a = k * 4 + band;
            quad_indices(s, k * 18 + band * 6, a, a + 1, a + 5, a + 4);
        }
    }
}

void DrawList::fill_convex(std::span<const Vec2> points, Color color) {
    if (points.size() > kMaxPathPoints || !finite(color)) return drop();
    if (!clean_path(points, true, path_)) return drop();
    const std::size_t n = path_.size();
    if (n < 3) return;
    const float area = doubled_area(path_);
    if (std::fabs(area) < 1e-3f) return;
    const std::uint32_t packed = color.to_rgba8();
    Vec2 lo, hi;
    bounds(path_, lo, hi);
    if (transparent(packed) || !overlaps_clip(lo.x - 4, lo.y - 4, hi.x + 4, hi.y + 4)) return;
    const float side = area > 0 ? kHalfFringe : -kHalfFringe;
    inner_.clear();
    outer_.clear();
    for (std::size_t k = 0; k < n; ++k) {
        const Vec2 m = miter(normal_of(path_[(k + n - 1) % n], path_[k]), normal_of(path_[k], path_[(k + 1) % n]));
        inner_.push_back(path_[k] - m * side);
        outer_.push_back(path_[k] + m * side);
    }
    fill_path(inner_, outer_, packed);
}

void DrawList::fill_polygon(std::span<const Vec2> points, Color color) {
    if (points.size() > kMaxPolygonPoints || !finite(color)) return drop();
    if (!clean_path(points, true, path_)) return drop();
    const std::size_t n = path_.size();
    if (n < 3) return;
    const float area = doubled_area(path_);
    if (std::fabs(area) < 1e-3f) return;
    const std::uint32_t packed = color.to_rgba8();
    Vec2 lo, hi;
    bounds(path_, lo, hi);
    if (transparent(packed) || !overlaps_clip(lo.x - 4, lo.y - 4, hi.x + 4, hi.y + 4)) return;

    // Ear clipping, walking the outline clockwise.
    ears_.clear();  // triples of indices into path_
    std::vector<std::uint32_t>& left = polygonLeft_;
    left.resize(n);
    for (std::size_t k = 0; k < n; ++k) left[k] = std::uint32_t(area > 0 ? k : n - 1 - k);
    const auto inside = [](Vec2 p, Vec2 a, Vec2 b, Vec2 c) {
        return turn(b - a, p - a) >= 0 && turn(c - b, p - b) >= 0 && turn(a - c, p - c) >= 0;
    };
    std::size_t cursor = 0;
    std::size_t misses = 0;
    while (left.size() > 3 && misses < left.size()) {
        const std::size_t m = left.size();
        const std::uint32_t ia = left[(cursor + m - 1) % m], ib = left[cursor % m], ic = left[(cursor + 1) % m];
        const Vec2 a = path_[ia], b = path_[ib], c = path_[ic];
        bool ear = turn(b - a, c - b) > 0;
        for (std::size_t k = 0; ear && k < m; ++k) {
            const std::uint32_t ip = left[k];
            if (ip == ia || ip == ib || ip == ic) continue;
            const Vec2 p = path_[ip];
            if (p == a || p == b || p == c) continue;
            ear = !inside(p, a, b, c);
        }
        if (ear) {
            ears_.insert(ears_.end(), {ia, ib, ic});
            left.erase(left.begin() + std::ptrdiff_t(cursor % m));
            cursor = cursor % m == 0 ? 0 : cursor % m - 1;
            misses = 0;
        } else {
            cursor = (cursor + 1) % m;
            ++misses;
        }
    }
    if (left.size() == 3) ears_.insert(ears_.end(), {left[0], left[1], left[2]});
    if (ears_.empty()) return;

    const float side = area > 0 ? kHalfFringe : -kHalfFringe;
    Span s;
    if (!reserve(white_.view, false, 2 * n, ears_.size() + n * 6, s)) return;
    const Vec2 uv(white_.u, white_.v);
    const std::uint32_t clear = packed & 0x00FFFFFFu;
    for (std::size_t k = 0; k < n; ++k) {
        const Vec2 m = miter(normal_of(path_[(k + n - 1) % n], path_[k]), normal_of(path_[k], path_[(k + 1) % n]));
        put(s, k, path_[k] - m * side, uv, packed);
        put(s, n + k, path_[k] + m * side, uv, clear);
    }
    std::size_t index = 0;
    for (const std::uint32_t e : ears_) s.i[index++] = std::uint16_t(s.base + e);
    for (std::size_t k = 0; k < n; ++k, index += 6) {
        const std::size_t next = (k + 1) % n;
        quad_indices(s, index, k, n + k, n + next, next);
    }
}

void DrawList::quad(std::uint32_t view, Vec2 min, Vec2 max, Vec2 uv0, Vec2 uv1, std::uint32_t color, bool nearest) {
    textured(view, -1, min, max, uv0, uv1, color, nearest);
}

void DrawList::textured(std::uint32_t view, int page, Vec2 min, Vec2 max, Vec2 uv0, Vec2 uv1, std::uint32_t color,
                        bool nearest) {
    if (!in_range(min) || !in_range(max) || !in_range(uv0) || !in_range(uv1)) return drop();
    if (view != 0) page = -1;
    if ((view == 0 && page < 0) || max.x <= min.x || max.y <= min.y || transparent(color)) return;
    if (!overlaps_clip(min.x, min.y, max.x, max.y)) return;
    Span s;
    if (!reserve(view, nearest, 4, 6, s, page)) return;
    put(s, 0, min, uv0, color);
    put(s, 1, {max.x, min.y}, {uv1.x, uv0.y}, color);
    put(s, 2, max, uv1, color);
    put(s, 3, {min.x, max.y}, {uv0.x, uv1.y}, color);
    quad_indices(s, 0, 0, 1, 2, 3);
}

void DrawList::image_quad(std::uint32_t view, const std::array<Vec2, 4>& corners, const std::array<Vec2, 4>& uv,
                          Color tint, bool nearest) {
    for (std::size_t k = 0; k < 4; ++k)
        if (!in_range(corners[k]) || !in_range(uv[k])) return drop();
    if (!finite(tint)) return drop();
    const std::uint32_t color = tint.to_rgba8();
    if (view == 0 || transparent(color)) return;
    Vec2 lo = corners[0], hi = corners[0];
    for (const Vec2 p : corners) {
        lo = {std::min(lo.x, p.x), std::min(lo.y, p.y)};
        hi = {std::max(hi.x, p.x), std::max(hi.y, p.y)};
    }
    if (!overlaps_clip(lo.x, lo.y, hi.x, hi.y)) return;
    Span s;
    if (!reserve(view, nearest, 4, 6, s)) return;
    for (std::size_t k = 0; k < 4; ++k) put(s, k, corners[k], uv[k], color);
    quad_indices(s, 0, 0, 1, 2, 3);
}

void DrawList::shade(const std::array<Vec2, 4>& corners, const std::array<Color, 4>& colors) {
    for (std::size_t k = 0; k < 4; ++k)
        if (!in_range(corners[k]) || !finite(colors[k])) return drop();
    float x0 = corners[0].x, x1 = x0, y0 = corners[0].y, y1 = y0;
    for (const Vec2 p : corners) {
        x0 = std::min(x0, p.x);
        x1 = std::max(x1, p.x);
        y0 = std::min(y0, p.y);
        y1 = std::max(y1, p.y);
    }
    if (!overlaps_clip(x0, y0, x1, y1)) return;
    Span s;
    if (!reserve(white_.view, false, 4, 6, s)) return;
    const Vec2 uv(white_.u, white_.v);
    for (std::size_t k = 0; k < 4; ++k) put(s, k, corners[k], uv, colors[k].to_rgba8());
    quad_indices(s, 0, 0, 1, 2, 3);
}

void DrawList::image(std::uint32_t view, const Rect& r, Vec2 uv0, Vec2 uv1, Color tint, bool nearest) {
    if (!in_range(r) || !finite(tint)) return drop();
    quad(view, r.min(), r.max(), uv0, uv1, tint.to_rgba8(), nearest);
}

void DrawList::nine_slice(std::uint32_t view, Vec2 textureSize, const Rect& r, const EdgeInsets& insets,
                          float insetScale, Color tint, bool nearest) {
    if (!in_range(textureSize) || !in_range(r) || !in_range(insetScale) || !finite(tint) || !in_range(insets.left) ||
        !in_range(insets.top) || !in_range(insets.right) || !in_range(insets.bottom))
        return drop();
    if (textureSize.x <= 0 || textureSize.y <= 0 || r.w <= 0 || r.h <= 0) return;
    // The insets in texels, inside the picture, and in pixels, inside the box.
    const float left = std::clamp(insets.left, 0.0f, textureSize.x);
    const float right = std::clamp(insets.right, 0.0f, textureSize.x - left);
    const float upper = std::clamp(insets.top, 0.0f, textureSize.y);
    const float lower = std::clamp(insets.bottom, 0.0f, textureSize.y - upper);
    const float scale = std::max(insetScale, 0.0f);
    float l = left * scale, rr = right * scale, t = upper * scale, b = lower * scale;
    if (l + rr > r.w) {
        const float f = r.w / (l + rr);
        l *= f;
        rr *= f;
    }
    if (t + b > r.h) {
        const float f = r.h / (t + b);
        t *= f;
        b *= f;
    }
    const float x[4] = {r.x, std::round(r.x + l), std::round(r.x + r.w - rr), r.x + r.w};
    const float y[4] = {r.y, std::round(r.y + t), std::round(r.y + r.h - b), r.y + r.h};
    const float u[4] = {0.0f, left / textureSize.x, 1.0f - right / textureSize.x, 1.0f};
    const float v[4] = {0.0f, upper / textureSize.y, 1.0f - lower / textureSize.y, 1.0f};
    const std::uint32_t packed = tint.to_rgba8();
    for (int j = 0; j < 3; ++j)
        for (int i = 0; i < 3; ++i)
            quad(view, {x[i], y[j]}, {x[i + 1], y[j + 1]}, {u[i], v[j]}, {u[i + 1], v[j + 1]}, packed, nearest);
}

void DrawList::checkerboard(const Rect& r, float cell, Color a, Color b) {
    if (!in_range(r) || !in_range(cell) || !finite(a) || !finite(b)) return drop();
    if (r.w <= 0 || r.h <= 0 || cell <= 0 || !overlaps_clip(r.x, r.y, r.x + r.w, r.y + r.h)) return;
    cell = std::max(cell, 1.0f);
    const Rect window = clip();
    const float x0 = std::max(r.x, window.x), x1 = std::min(r.x + r.w, window.x + window.w);
    const float y0 = std::max(r.y, window.y), y1 = std::min(r.y + r.h, window.y + window.h);
    constexpr float kMostCells = 16384.0f;
    while (((x1 - x0) / cell + 2) * ((y1 - y0) / cell + 2) > kMostCells) cell *= 2;
    const int i0 = int(std::floor((x0 - r.x) / cell)), i1 = int(std::ceil((x1 - r.x) / cell));
    const int j0 = int(std::floor((y0 - r.y) / cell)), j1 = int(std::ceil((y1 - r.y) / cell));
    // Two neighbours share a boundary on a whole pixel: two soft edges in one pixel would let the background through. Only
    // the outside of the board is where the caller put it.
    const auto boundary = [cell](int k, float from, float size) {
        const float at = float(k) * cell;
        if (k <= 0) return from;
        return at >= size ? from + size : std::clamp(std::round(from + at), from, from + size);
    };
    for (int j = j0; j < j1; ++j) {
        const float upper = boundary(j, r.y, r.h), lower = boundary(j + 1, r.y, r.h);
        for (int i = i0; i < i1; ++i) {
            const float left = boundary(i, r.x, r.w), right = boundary(i + 1, r.x, r.w);
            rect({left, upper, right - left, lower - upper}, ((i + j) & 1) ? b : a);
        }
    }
}

const render::UiFrame& DrawList::frame(std::span<const render::UiDrawList> others, Layer below) {
    lists_.clear();
    for (int k = 0; k < kLayerCount; ++k) {
        const LayerData& l = layers_[std::size_t(k)];
        if (!l.commands.empty()) {
            render::UiDrawList list;
            list.vertices = l.vertices.data();
            list.vertexCount = int(l.vertices.size());
            list.indices = l.indices.data();
            list.indexCount = int(l.indices.size());
            list.commands = l.commands.data();
            list.commandCount = int(l.commands.size());
            lists_.push_back(list);
        }
        if (Layer(k) == below) lists_.insert(lists_.end(), others.begin(), others.end());
    }
    frame_ = {};
    frame_.scaleX = frame_.scaleY = size_.scale;
    frame_.displayWidth = display_size(size_.width, size_.scale);
    frame_.displayHeight = display_size(size_.height, size_.scale);
    frame_.lists = lists_.data();
    frame_.listCount = int(lists_.size());
    return frame_;
}

std::size_t DrawList::vertex_count() const { return totalVertices_; }

std::size_t DrawList::index_count() const {
    std::size_t n = 0;
    for (const LayerData& l : layers_) n += l.indices.size();
    return n;
}

std::size_t DrawList::command_count() const {
    std::size_t n = 0;
    for (const LayerData& l : layers_) n += l.commands.size();
    return n;
}

}  // namespace fa::toolui
