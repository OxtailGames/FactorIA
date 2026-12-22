// The painting kernel (fa/tooling/model_paint.h): texels, their surface points and a tree of the triangles. CPU only, serial,
// deterministic: + - * / and square roots, fa::det for the trigonometry, ties broken by index.
#include "fa/tooling/model_paint.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>
#include <numeric>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/bvh.h"
#include "fa/scene/model_select.h"
#include "fa/scene/model_texture.h"

namespace fa {

namespace {

constexpr float kFacingBand = 0.15f;  // of the cosine: how soft the edge of the facing test is
constexpr std::size_t kLeafSize = 4;
constexpr std::size_t kMaxPairs = std::size_t(1) << 23;  // (triangle, part of the stroke) pairs held at once

float saturate01(float v) { return v > 0.0f ? (v < 1.0f ? v : 1.0f) : 0.0f; }  // NaN gives 0

Vec3 unit_or_zero(Vec3 v) {
    const float l = length(v);
    return l > 1e-12f ? v / l : Vec3{};
}

struct Box {
    Vec3 lo{std::numeric_limits<float>::max(), std::numeric_limits<float>::max(), std::numeric_limits<float>::max()};
    Vec3 hi{-std::numeric_limits<float>::max(), -std::numeric_limits<float>::max(), -std::numeric_limits<float>::max()};
    void add(Vec3 p) {
        lo = min(lo, p);
        hi = max(hi, p);
    }
    void add(const Box& b) {
        lo = min(lo, b.lo);
        hi = max(hi, b.hi);
    }
    // does the segment a..b come within the box grown by `grow`? (slab test; conservative for the distance `grow`)
    bool near_segment(Vec3 a, Vec3 b, float grow) const {
        float t0 = 0.0f, t1 = 1.0f;
        const float from[3] = {a.x, a.y, a.z}, dir[3] = {b.x - a.x, b.y - a.y, b.z - a.z};
        const float low[3] = {lo.x - grow, lo.y - grow, lo.z - grow}, high[3] = {hi.x + grow, hi.y + grow, hi.z + grow};
        for (int k = 0; k < 3; ++k) {
            if (std::fabs(dir[k]) < 1e-12f) {
                if (from[k] < low[k] || from[k] > high[k]) return false;
                continue;
            }
            float n = (low[k] - from[k]) / dir[k], f = (high[k] - from[k]) / dir[k];
            if (n > f) std::swap(n, f);
            t0 = std::max(t0, n);
            t1 = std::min(t1, f);
            if (t0 > t1) return false;
        }
        return true;
    }
    float distance2(Vec3 p) const {
        const Vec3 d = max(max(lo - p, p - hi), Vec3{0, 0, 0});
        return dot(d, d);
    }
};

// The closest point of triangle abc to p, as barycentric weights of b and c (Ericson, Real-Time Collision Detection 5.1.5).
Vec2 closest_on_triangle(Vec3 p, Vec3 a, Vec3 b, Vec3 c) {
    const Vec3 ab = b - a, ac = c - a, ap = p - a;
    const float d1 = dot(ab, ap), d2 = dot(ac, ap);
    if (d1 <= 0 && d2 <= 0) return {0, 0};
    const Vec3 bp = p - b;
    const float d3 = dot(ab, bp), d4 = dot(ac, bp);
    if (d3 >= 0 && d4 <= d3) return {1, 0};
    const float vc = d1 * d4 - d3 * d2;
    if (vc <= 0 && d1 >= 0 && d3 <= 0) return {d1 / (d1 - d3), 0};
    const Vec3 cp = p - c;
    const float d5 = dot(ab, cp), d6 = dot(ac, cp);
    if (d6 >= 0 && d5 <= d6) return {0, 1};
    const float vb = d5 * d2 - d1 * d6;
    if (vb <= 0 && d2 >= 0 && d6 <= 0) return {0, d2 / (d2 - d6)};
    const float va = d3 * d6 - d5 * d4;
    if (va <= 0 && (d4 - d3) >= 0 && (d5 - d6) >= 0) {
        const float w = (d4 - d3) / ((d4 - d3) + (d5 - d6));
        return {1 - w, w};
    }
    const float sum = va + vb + vc;
    if (!(std::fabs(sum) > 1e-30f)) return {0, 0};
    return {vb / sum, vc / sum};
}

// One straight piece of a stroke, with the surface normals at its ends (zero: unknown) and the mirror it was made by.
struct Segment {
    Vec3 a, b, na, nb;
    int mirror = 0;  // bit 0 x, 1 y, 2 z
    Box box;
};

Vec3 mirrored(Vec3 v, int mask) {
    return {(mask & 1) ? -v.x : v.x, (mask & 2) ? -v.y : v.y, (mask & 4) ? -v.z : v.z};
}

// The stencil ready to be sampled.
struct Projection {
    const PaintStencil* stencil = nullptr;
    Vec3 n{}, right{}, up{};
    float depth = 0, cosMax = 0;

    explicit Projection(const PaintStencil& s) : stencil(&s) {
        // the frame of a decal (model_texture_paint.cpp)
        n = normalize(s.normal);
        const Vec3 upRef = std::fabs(n.y) > 0.99f ? Vec3{0, 0, -1} : Vec3{0, 1, 0};
        const Vec3 r = normalize(cross(upRef, n));
        const Vec3 u = cross(n, r);
        float sn, cs;
        det::sin_cos(s.rotation * kDegToRad, sn, cs);
        right = r * cs + u * sn;
        up = u * cs - r * sn;
        depth = s.depth > 0 ? s.depth : std::min(s.size.x, s.size.y);
        cosMax = det::cos(s.maxAngle * kDegToRad);
    }

    // The picture at surface point p with normal pn: straight rgba, alpha 0 outside it. Bilinear, premultiplied so the colour
    // of transparent pixels does not leak.
    Vec4 sample(Vec3 p, Vec3 pn) const {
        if (dot(pn, n) < cosMax) return {};
        const Vec3 rel = p - stencil->position;
        if (std::fabs(dot(rel, n)) > depth) return {};
        const float s = 0.5f + dot(rel, right) / stencil->size.x, t = 0.5f - dot(rel, up) / stencil->size.y;
        if (!(s >= 0 && s <= 1 && t >= 0 && t <= 1)) return {};
        const Image& img = stencil->image;
        const float x = s * float(img.width) - 0.5f, y = t * float(img.height) - 0.5f;
        const float fx = std::floor(x), fy = std::floor(y);
        const float tx = x - fx, ty = y - fy;
        const auto clampIndex = [](int v, int size) { return std::clamp(v, 0, size - 1); };
        const int x0 = clampIndex(int(fx), img.width), x1 = clampIndex(int(fx) + 1, img.width);
        const int y0 = clampIndex(int(fy), img.height), y1 = clampIndex(int(fy) + 1, img.height);
        Vec4 sum{};
        const auto add = [&](int px, int py, float w) {
            const std::uint8_t* q = &img.rgba[(std::size_t(py) * std::size_t(img.width) + std::size_t(px)) * 4];
            const float a = float(q[3]) / 255.0f * w;
            sum.x += float(q[0]) / 255.0f * a;
            sum.y += float(q[1]) / 255.0f * a;
            sum.z += float(q[2]) / 255.0f * a;
            sum.w += a;
        };
        add(x0, y0, (1 - tx) * (1 - ty));
        add(x1, y0, tx * (1 - ty));
        add(x0, y1, (1 - tx) * ty);
        add(x1, y1, tx * ty);
        if (!(sum.w > 0)) return {};
        return {sum.x / sum.w, sum.y / sum.w, sum.z / sum.w, sum.w};
    }
};

std::uint8_t to_byte(float v) { return std::uint8_t(std::lround(saturate01(v) * 255.0f)); }

}  // namespace

const char* paint_channel_name(PaintChannel channel) {
    switch (channel) {
        case PaintChannel::Base: return "base";
        case PaintChannel::Roughness: return "roughness";
        case PaintChannel::Metal: return "metal";
        case PaintChannel::Height: return "height";
        case PaintChannel::Emission: return "emission";
    }
    return "";
}

std::optional<PaintChannel> parse_paint_channel(std::string_view name) {
    for (const PaintChannel c : kPaintChannels)
        if (name == paint_channel_name(c)) return c;
    return std::nullopt;
}

bool paint_channel_is_grey(PaintChannel channel) {
    return channel == PaintChannel::Roughness || channel == PaintChannel::Metal || channel == PaintChannel::Height;
}

struct PaintCanvas::Data {
    ModelTexelMap map;
    // the texels of each mesh triangle, ascending: texels[first[t] .. first[t + 1])
    std::vector<std::uint32_t> first, texels;
    std::vector<float> texel;       // per triangle: the side of one of its texels in metres
    float maxTexel = 0;             // the largest of them
    std::vector<std::string> part;  // per triangle
    std::vector<std::string> partNames;
    ModelMesh soup;  // for face queries
    ModelEditContext context;

    struct Node {
        Box box;
        std::uint32_t a = 0, b = 0;  // inner: the children; leaf: first of `order` and count
        bool leaf = false;
    };
    std::vector<Node> nodes;
    std::vector<std::uint32_t> order;
    std::vector<Box> boxes;  // per triangle
    TriBvh rays;

    std::size_t triangles() const { return boxes.size(); }

    std::uint32_t build(std::uint32_t from, std::uint32_t count) {
        const std::uint32_t id = std::uint32_t(nodes.size());
        nodes.emplace_back();
        Box box, centres;
        for (std::uint32_t i = from; i < from + count; ++i) {
            box.add(boxes[order[i]]);
            centres.add((boxes[order[i]].lo + boxes[order[i]].hi) * 0.5f);
        }
        nodes[id].box = box;
        if (count <= kLeafSize) {
            nodes[id].leaf = true;
            nodes[id].a = from;
            nodes[id].b = count;
            return id;
        }
        const Vec3 extent = centres.hi - centres.lo;
        const int axis = extent.x >= extent.y && extent.x >= extent.z ? 0 : extent.y >= extent.z ? 1 : 2;
        const auto key = [&](std::uint32_t t) {
            const Vec3 c = boxes[t].lo + boxes[t].hi;
            return axis == 0 ? c.x : axis == 1 ? c.y : c.z;
        };
        const std::uint32_t half = count / 2;
        std::nth_element(order.begin() + from, order.begin() + from + half, order.begin() + from + count,
                         [&](std::uint32_t l, std::uint32_t r) {
                             const float kl = key(l), kr = key(r);
                             return kl != kr ? kl < kr : l < r;
                         });
        const std::uint32_t left = build(from, half);
        const std::uint32_t right = build(from + half, count - half);
        nodes[id].a = left;
        nodes[id].b = right;
        return id;
    }

    // Every triangle of the leaves whose box the segment comes within `grow` of.
    template <class F>
    void near_segment(Vec3 a, Vec3 b, float grow, F&& visit) const {
        std::vector<std::uint32_t> stack{0};
        while (!stack.empty()) {
            const Node& n = nodes[stack.back()];
            stack.pop_back();
            if (!n.box.near_segment(a, b, grow)) continue;
            if (!n.leaf) {
                stack.push_back(n.b);
                stack.push_back(n.a);
                continue;
            }
            for (std::uint32_t i = n.a; i < n.a + n.b; ++i)
                if (boxes[order[i]].near_segment(a, b, grow)) visit(order[i]);
        }
    }

    // The shading normal of the nearest surface within `reach` of p; zero when there is none.
    Vec3 normal_near(Vec3 p, float reach) const {
        float best = reach * reach;
        std::uint32_t tri = std::numeric_limits<std::uint32_t>::max();
        Vec2 at{};
        std::vector<std::uint32_t> stack{0};
        while (!stack.empty()) {
            const Node& n = nodes[stack.back()];
            stack.pop_back();
            if (n.box.distance2(p) > best) continue;
            if (!n.leaf) {
                stack.push_back(n.b);
                stack.push_back(n.a);
                continue;
            }
            for (std::uint32_t i = n.a; i < n.a + n.b; ++i) {
                const std::uint32_t t = order[i];
                const auto& c = map.positions[t];
                const Vec2 w = closest_on_triangle(p, c[0], c[1], c[2]);
                const Vec3 q = c[0] + (c[1] - c[0]) * w.x + (c[2] - c[0]) * w.y;
                const float d = dot(q - p, q - p);
                if (d < best || (d == best && t < tri)) {
                    best = d;
                    tri = t;
                    at = w;
                }
            }
        }
        if (tri == std::numeric_limits<std::uint32_t>::max()) return {};
        const auto& v = map.normals[tri];
        return unit_or_zero(v[0] * (1 - at.x - at.y) + v[1] * at.x + v[2] * at.y);
    }

    // Which triangles the mask lets through.
    Result<std::vector<char>> allowed(const PaintMask& mask) const {
        std::vector<char> ok(triangles(), 1);
        if (!mask.parts.empty()) {
            for (std::size_t i = 0; i < mask.parts.size(); ++i)
                if (!std::binary_search(partNames.begin(), partNames.end(), mask.parts[i]))
                    return make_error(std::format("parts[{}]: the model has no part named '{}'.", i, mask.parts[i]),
                                      partNames.empty()
                                          ? "The model has no named parts: give its nodes a `part`, or leave `parts` out."
                                          : "Parts: " + join(partNames, ", ") + "." +
                                                did_you_mean(mask.parts[i], partNames));
            const std::set<std::string> wanted(mask.parts.begin(), mask.parts.end());
            for (std::size_t t = 0; t < ok.size(); ++t) ok[t] = wanted.contains(part[t]) ? 1 : 0;
        }
        if (!mask.faces.is_null()) {
            std::vector<ModelIssue> issues;
            check_model_selection(mask.faces, ModelSelectKind::Faces, "/faces", issues);
            if (!issues.empty()) return make_error(issues[0].pointer + ": " + issues[0].message, issues[0].hint);
            const std::vector<char> chosen = model_select_triangles(soup, mask.faces, context);
            for (std::size_t t = 0; t < ok.size(); ++t)
                if (t >= chosen.size() || !chosen[t]) ok[t] = 0;
        }
        return ok;
    }

    // Sorts the hits by texel and measures the rectangle.
    void finish(PaintCoverage& out, std::vector<std::uint32_t>&& hit, std::vector<float>&& amount,
                std::vector<std::array<std::uint8_t, 4>>&& colors) const {
        std::vector<std::uint32_t> at(hit.size());
        std::iota(at.begin(), at.end(), 0u);
        std::sort(at.begin(), at.end(), [&](std::uint32_t l, std::uint32_t r) { return hit[l] < hit[r]; });
        out.size = map.size;
        out.texels.reserve(hit.size());
        out.amount.reserve(hit.size());
        int x0 = map.size, y0 = map.size, x1 = -1, y1 = -1;
        for (const std::uint32_t i : at) {
            const std::uint32_t texelAt = hit[i];
            out.texels.push_back(texelAt);
            out.amount.push_back(amount[i]);
            if (!colors.empty()) out.colors.push_back(colors[i]);
            const int x = int(texelAt % std::uint32_t(map.size)), y = int(texelAt / std::uint32_t(map.size));
            x0 = std::min(x0, x);
            y0 = std::min(y0, y);
            x1 = std::max(x1, x);
            y1 = std::max(y1, y);
            if (!map.bled[texelAt]) ++out.surface;
        }
        if (x1 >= 0) out.rect = {x0, y0, x1 - x0 + 1, y1 - y0 + 1};
    }
};

PaintCanvas::PaintCanvas(std::unique_ptr<Data> data) : d_(std::move(data)) {}
PaintCanvas::PaintCanvas(PaintCanvas&&) noexcept = default;
PaintCanvas& PaintCanvas::operator=(PaintCanvas&&) noexcept = default;
PaintCanvas::~PaintCanvas() = default;

int PaintCanvas::size() const { return d_->map.size; }
const std::vector<std::string>& PaintCanvas::parts() const { return d_->partNames; }

Result<PaintCanvas> PaintCanvas::prepare(const MeshData& mesh, int size, int bleed) {
    auto map = model_texel_map(mesh, size, bleed);
    if (!map.ok()) return map.error();
    auto d = std::make_unique<Data>();
    d->map = std::move(*map);
    const std::size_t tris = d->map.positions.size();

    d->first.assign(tris + 1, 0);
    for (const std::int32_t t : d->map.triangle)
        if (t >= 0) ++d->first[std::size_t(t) + 1];
    for (std::size_t t = 0; t < tris; ++t) d->first[t + 1] += d->first[t];
    d->texels.resize(d->first[tris]);
    {
        std::vector<std::uint32_t> next(d->first.begin(), d->first.end() - 1);
        for (std::size_t i = 0; i < d->map.triangle.size(); ++i)
            if (const std::int32_t t = d->map.triangle[i]; t >= 0)
                d->texels[next[std::size_t(t)]++] = std::uint32_t(i);
    }

    d->boxes.resize(tris);
    d->texel.resize(tris);
    d->part.resize(tris);
    std::vector<Vec3> corners;
    corners.reserve(tris * 3);
    for (std::size_t t = 0; t < tris; ++t) {
        const auto& p = d->map.positions[t];
        for (const Vec3& v : p) {
            d->boxes[t].add(v);
            corners.push_back(v);
        }
        const float area = length(cross(p[1] - p[0], p[2] - p[0]));
        float uvArea = 0;
        std::array<Vec2, 3> uv{};
        for (std::size_t k = 0; k < 3; ++k) {
            const std::size_t v = mesh.indices[t * 3 + k];
            uv[k] = {mesh.uvs[v * 2] * float(size), mesh.uvs[v * 2 + 1] * float(size)};
        }
        uvArea = std::fabs((uv[1].x - uv[0].x) * (uv[2].y - uv[0].y) - (uv[2].x - uv[0].x) * (uv[1].y - uv[0].y));
        d->texel[t] = uvArea > 1e-6f ? std::sqrt(area / uvArea) : 0.0f;
        d->maxTexel = std::max(d->maxTexel, d->texel[t]);
    }

    ModelMesh& soup = d->soup;
    soup.positions.resize(mesh.vertex_count());
    soup.normals.resize(mesh.vertex_count());
    soup.uvs.resize(mesh.vertex_count());
    for (std::size_t v = 0; v < mesh.vertex_count(); ++v) {
        soup.positions[v] = {mesh.positions[v * 3], mesh.positions[v * 3 + 1], mesh.positions[v * 3 + 2]};
        if (v * 3 + 2 < mesh.normals.size())
            soup.normals[v] = {mesh.normals[v * 3], mesh.normals[v * 3 + 1], mesh.normals[v * 3 + 2]};
        soup.uvs[v] = {mesh.uvs[v * 2], mesh.uvs[v * 2 + 1]};
    }
    soup.indices = mesh.indices;
    soup.triParts.assign(tris, 0);
    std::set<std::string> names;
    for (std::size_t s = 0; s < mesh.submeshes.size(); ++s) {
        const MeshSubmesh& sm = mesh.submeshes[s];
        d->context.partNames.push_back(sm.part);
        d->context.materialNames.push_back(sm.material.name);
        if (!sm.part.empty()) names.insert(sm.part);
        const std::size_t end = std::min<std::size_t>(tris, (std::size_t(sm.start) + sm.count) / 3);
        for (std::size_t t = sm.start / 3; t < end; ++t) {
            soup.triParts[t] = std::uint32_t(s);
            d->part[t] = sm.part;
        }
    }
    d->context.toModel = Mat4::identity();
    d->partNames.assign(names.begin(), names.end());

    d->order.resize(tris);
    std::iota(d->order.begin(), d->order.end(), 0u);
    d->nodes.reserve(tris);
    d->build(0, std::uint32_t(tris));
    d->rays.build(std::move(corners));
    return PaintCanvas(std::move(d));
}

Result<PaintCoverage> PaintCanvas::fill(const PaintMask& mask) const {
    auto ok = d_->allowed(mask);
    if (!ok.ok()) return ok.error();
    PaintCoverage out;
    std::vector<std::uint32_t> hit;
    for (std::size_t t = 0; t < d_->triangles(); ++t) {
        if (!(*ok)[t]) continue;
        hit.insert(hit.end(), d_->texels.begin() + d_->first[t], d_->texels.begin() + d_->first[t + 1]);
    }
    std::vector<float> amount(hit.size(), 1.0f);
    d_->finish(out, std::move(hit), std::move(amount), {});
    return out;
}

Result<PaintCoverage> PaintCanvas::stroke(const PaintStroke& s) const {
    const auto finite = [](Vec3 v) {
        return std::fabs(v.x) <= kPaintMaxCoordinate && std::fabs(v.y) <= kPaintMaxCoordinate &&
               std::fabs(v.z) <= kPaintMaxCoordinate;  // false for NaN
    };
    if (s.points.size() > std::size_t(kPaintMaxPoints))
        return make_error(std::format("points: {} points are more than the {} of one stroke.", s.points.size(),
                                      kPaintMaxPoints),
                          "Send the stroke in pieces.");
    if (s.points.empty() && !s.stencil)
        return make_error("points: a stroke needs at least one point.",
                          "Give points in model space, such as [[0, 0.5, 0.5]], or a stencil.");
    if (!s.normals.empty() && s.normals.size() != s.points.size())
        return make_error("normals: there must be one per point.", "Leave `normals` out to read them from the surface.");
    for (std::size_t i = 0; i < s.points.size(); ++i)
        if (!finite(s.points[i]))
            return make_error(std::format("points[{}]: not a finite position near the model.", i), "Use metres.");
    for (std::size_t i = 0; i < s.normals.size(); ++i)
        if (!finite(s.normals[i]))
            return make_error(std::format("normals[{}]: not a finite direction.", i), "Use a unit vector.");
    if (!(s.radius > 0 && s.radius <= kPaintMaxRadius))
        return make_error("radius: it must be above 0 and at most 1000 metres.", "For example 0.05.");
    if (s.stencil) {
        const PaintStencil& st = *s.stencil;
        if (st.image.empty() ||
            st.image.rgba.size() < std::size_t(st.image.width) * std::size_t(st.image.height) * 4)
            return make_error("stencil.image: the picture is empty.", "Give a PNG or JPG with pixels.");
        if (!finite(st.position) || !finite(st.normal) || !(length(st.normal) > 1e-6f) || !(st.size.x > 0) ||
            !(st.size.y > 0) || !(st.size.x <= kPaintMaxCoordinate) || !(st.size.y <= kPaintMaxCoordinate))
            return make_error("stencil: position, normal and size must be finite, and normal and size not zero.",
                              "For example {\"position\": [0, 0, 0.5], \"normal\": \"front\", \"size\": 0.3}.");
    }

    auto ok = d_->allowed(s.mask);
    if (!ok.ok()) return ok.error();
    std::optional<Projection> projection;
    if (s.stencil) projection.emplace(*s.stencil);

    const int mirrorMask = (s.mirrorX ? 1 : 0) | (s.mirrorY ? 2 : 0) | (s.mirrorZ ? 4 : 0);
    std::vector<int> mirrors;
    for (int m = 0; m < 8; ++m)
        if ((m & mirrorMask) == m) mirrors.push_back(m);

    // Points closer than a sixteenth of the radius to the last one kept add nothing that shows: dense input costs no more.
    std::vector<std::size_t> kept;
    const float spacing = s.radius / 16.0f;
    for (std::size_t i = 0; i < s.points.size(); ++i)
        if (kept.empty() || i + 1 == s.points.size() || length(s.points[i] - s.points[kept.back()]) >= spacing)
            kept.push_back(i);

    std::vector<Segment> segments;
    for (const int m : mirrors) {
        std::vector<Vec3> at, normal;
        for (const std::size_t i : kept) {
            at.push_back(mirrored(s.points[i], m));
            normal.push_back(s.normals.empty() ? d_->normal_near(at.back(), s.radius)
                                               : unit_or_zero(mirrored(s.normals[i], m)));
        }
        const std::size_t pieces = at.size() > 1 ? at.size() - 1 : at.size();
        for (std::size_t k = 0; k < pieces; ++k) {
            const std::size_t next = std::min(k + 1, at.size() - 1);
            Segment seg{at[k], at[next], normal[k], normal[next], m, {}};
            if (length(seg.na) == 0) seg.na = seg.nb;
            if (length(seg.nb) == 0) seg.nb = seg.na;
            segments.push_back(seg);
        }
    }

    // ---- which parts of the stroke reach each triangle
    const std::size_t tris = d_->triangles();
    std::vector<std::vector<std::uint32_t>> reach(tris);
    std::int64_t work = 0;
    std::size_t pairs = 0;
    bool over = false;
    const auto add = [&](std::uint32_t t, std::uint32_t segment) {
        if (!(*ok)[t] || over) return;
        const std::int64_t count = std::int64_t(d_->first[t + 1] - d_->first[t]);
        if (count == 0) return;
        work += count;
        if (work > kPaintMaxWork || ++pairs > kMaxPairs) {
            over = true;
            return;
        }
        reach[t].push_back(segment);
    };
    if (segments.empty()) {
        // a stencil alone: every triangle, once per mirror
        for (std::uint32_t t = 0; t < tris; ++t)
            for (std::uint32_t k = 0; k < mirrors.size(); ++k) add(t, k);
    } else {
        for (std::uint32_t k = 0; k < segments.size() && !over; ++k)
            d_->near_segment(segments[k].a, segments[k].b, s.radius + d_->maxTexel,
                             [&](std::uint32_t t) { add(t, k); });
    }
    if (over)
        return make_error("The stroke is too much work: its radius reaches too much of the model too many times.",
                          "Use a smaller radius, send the stroke in pieces, or paint large areas with model.paint.layer "
                          "op \"fill\".");

    // ---- the texels
    const float cosMax = det::cos(s.maxAngle * kDegToRad);
    const bool anyFacing = s.maxAngle >= 180.0f;
    std::vector<std::uint32_t> hit;
    std::vector<float> amounts;
    std::vector<std::array<std::uint8_t, 4>> colors;
    for (std::size_t t = 0; t < tris; ++t) {
        if (reach[t].empty()) continue;
        // a full-strength edge would alias: it is smoothed over at least one texel
        const float side = d_->texel[t];
        float inner = s.radius * saturate01(s.hardness), outer = s.radius;
        if (outer - inner < side) {
            inner = std::max(0.0f, s.radius - side * 0.5f);
            outer = s.radius + side * 0.5f;
        }
        for (std::uint32_t at = d_->first[t]; at < d_->first[t + 1]; ++at) {
            const std::size_t i = d_->texels[at];
            const Vec3 p = d_->map.point(i), n = d_->map.normal(i);
            float best = 0;
            Vec4 bestColor{};
            if (segments.empty()) {
                for (const std::uint32_t k : reach[t]) {
                    const int m = mirrors[k];
                    const Vec4 c = projection->sample(mirrored(p, m), mirrored(n, m));
                    if (c.w > best) {
                        best = c.w;
                        bestColor = c;
                    }
                }
            } else {
                for (const std::uint32_t k : reach[t]) {
                    const Segment& seg = segments[k];
                    const Vec3 ab = seg.b - seg.a;
                    const float len2 = dot(ab, ab);
                    const float u = len2 > 0 ? saturate01(dot(p - seg.a, ab) / len2) : 0.0f;
                    const Vec3 off = p - (seg.a + ab * u);
                    const float d2 = dot(off, off);
                    if (!(d2 < outer * outer)) continue;
                    const float d = std::sqrt(d2);
                    float cover = 1;
                    if (d > inner) {
                        const float x = saturate01((d - inner) / (outer - inner));
                        cover = 1 - x * x * (3 - 2 * x);
                    }
                    if (!(cover > best)) continue;
                    const Vec3 sn = unit_or_zero(seg.na * (1 - u) + seg.nb * u);
                    if (!anyFacing && length(sn) > 0) cover *= saturate01((dot(n, sn) - cosMax) / kFacingBand);
                    if (!(cover > best)) continue;
                    Vec4 c{};
                    if (projection) {
                        c = projection->sample(mirrored(p, seg.mirror), mirrored(n, seg.mirror));
                        cover *= c.w;
                        if (!(cover > best)) continue;
                    }
                    best = cover;
                    bestColor = c;
                    if (best >= 1) break;
                }
            }
            if (!(best > 0.5f / 255.0f)) continue;  // too little to change a byte
            hit.push_back(std::uint32_t(i));
            amounts.push_back(std::min(best, 1.0f));
            if (projection)
                colors.push_back({to_byte(bestColor.x), to_byte(bestColor.y), to_byte(bestColor.z), 255});
        }
    }
    PaintCoverage out;
    d_->finish(out, std::move(hit), std::move(amounts), std::move(colors));
    return out;
}

std::optional<PaintHit> PaintCanvas::raycast(Vec3 origin, Vec3 direction) const {
    const Vec3 dir = unit_or_zero(direction);
    if (length(dir) == 0) return std::nullopt;
    RayHit hit;
    if (!d_->rays.closest(origin, dir, std::numeric_limits<float>::max(), -1, hit)) return std::nullopt;
    const std::size_t t = std::size_t(hit.tri);
    const auto& v = d_->map.normals[t];
    PaintHit out;
    out.point = origin + dir * hit.t;
    out.normal = unit_or_zero(v[0] * (1 - hit.u - hit.v) + v[1] * hit.u + v[2] * hit.v);
    out.triangle = hit.tri;
    out.part = d_->part[t];
    out.distance = hit.t;
    return out;
}

Result<PaintRect> paint_apply(Image& layer, const PaintCoverage& coverage, const PaintValue& value) {
    const std::size_t pixels = std::size_t(coverage.size) * std::size_t(coverage.size);
    if (coverage.size <= 0 || layer.width != coverage.size || layer.height != coverage.size ||
        layer.rgba.size() < pixels * 4)
        return make_error(std::format("the layer picture is {}x{}, and the atlas is {}x{}.", layer.width, layer.height,
                                      coverage.size, coverage.size),
                          "A painted layer is a picture the size of the atlas.");
    if (coverage.amount.size() != coverage.texels.size() ||
        (!coverage.colors.empty() && coverage.colors.size() != coverage.texels.size()))
        return make_error("the coverage is inconsistent.", "Use one made by PaintCanvas.");
    const float strength = saturate01(value.opacity) * (value.erase ? 1.0f : saturate01(value.color.w));
    int x0 = layer.width, y0 = layer.height, x1 = -1, y1 = -1;
    for (std::size_t k = 0; k < coverage.texels.size(); ++k) {
        const std::size_t i = coverage.texels[k];
        if (i >= pixels) return make_error("the coverage is inconsistent.", "Use one made by PaintCanvas.");
        const float a = saturate01(coverage.amount[k]) * strength;
        if (!(a > 0)) continue;
        std::uint8_t* px = &layer.rgba[i * 4];
        std::array<std::uint8_t, 4> now{px[0], px[1], px[2], px[3]};
        const float under = float(px[3]) / 255.0f;
        if (value.erase) {
            now[3] = to_byte(under * (1 - a));
            if (now[3] == 0) now = {0, 0, 0, 0};
        } else {
            Vec3 color = value.color.xyz();
            if (!coverage.colors.empty()) {
                const auto& c = coverage.colors[k];
                Vec3 s{float(c[0]) / 255.0f, float(c[1]) / 255.0f, float(c[2]) / 255.0f};
                if (value.grey) {
                    const float g = 0.2126f * s.x + 0.7152f * s.y + 0.0722f * s.z;
                    s = {g, g, g};
                }
                color = {s.x * color.x, s.y * color.y, s.z * color.z};
            }
            const float out = a + under * (1 - a);
            const Vec3 below{float(px[0]) / 255.0f, float(px[1]) / 255.0f, float(px[2]) / 255.0f};
            const Vec3 mixed = (color * a + below * (under * (1 - a))) / out;
            now = {to_byte(mixed.x), to_byte(mixed.y), to_byte(mixed.z), to_byte(out)};
        }
        if (now[0] == px[0] && now[1] == px[1] && now[2] == px[2] && now[3] == px[3]) continue;
        std::copy(now.begin(), now.end(), px);
        const int x = int(i % std::size_t(layer.width)), y = int(i / std::size_t(layer.width));
        x0 = std::min(x0, x);
        y0 = std::min(y0, y);
        x1 = std::max(x1, x);
        y1 = std::max(y1, y);
    }
    PaintRect rect;
    if (x1 >= 0) rect = {x0, y0, x1 - x0 + 1, y1 - y0 + 1};
    return rect;
}

}  // namespace fa
