#include "shadow_light_pages.h"

#include <algorithm>
#include <bit>
#include <cmath>

#include "local_shadows.h"

namespace fa::render {

namespace {

// The cells first..last (inclusive) of a row of the finest grid.
std::uint32_t cell_bits(int first, int last) {
    const std::uint32_t upTo = last >= 31 ? ~std::uint32_t(0) : (std::uint32_t(1) << (last + 1)) - 1;
    return upTo & ~((std::uint32_t(1) << first) - 1);
}

int cell_of(float uv) {
    if (!(uv > 0.0f)) return 0;  // NaN too
    return uv >= 1.0f ? kShadowFacePages - 1 : std::min(int(uv * float(kShadowFacePages)), kShadowFacePages - 1);
}

}  // namespace

LightFace light_face(Vec3 position, Vec3 direction, float range, float spotAngle, bool cube, int face) {
    LightFace f;
    f.position = position;
    if (cube) {
        const CubeFace basis = cube_face_basis(face);
        f.forward = basis.forward;
        f.up = basis.up;
    } else {
        spot_tile_basis(direction, f.forward, f.up);
        const float half = std::clamp(spotAngle, 1.0f, kMaxSpotTileAngle);
        f.tanHalf = std::tan(radians(half));
    }
    f.right = normalize(cross(f.forward, f.up));
    f.up = cross(f.right, f.forward);
    f.farPlane = std::max(range, 0.01f);
    f.nearPlane = std::min(std::max(0.05f, f.farPlane / 200.0f), f.farPlane * 0.5f);  // as the atlas tiles
    return f;
}

int face_pages(int mip) { return mip >= kShadowFaceMips ? 0 : kShadowFacePages >> std::max(mip, 0); }

int face_level_offset(int from, int mip) {
    const int first = face_pages(from), at = face_pages(mip);
    return (first * first - at * at) * 4 / 3;
}

int light_page_mip(float footprint, float distance, float tanHalf, float bias, int finest) {
    const float texel = 2.0f * tanHalf * std::max(distance, 1e-3f) / float(kShadowFacePages * kShadowPageTexels);
    const float level = std::floor(std::log2(std::max(footprint / std::max(texel, 1e-12f), 1e-6f)) + bias);
    if (!(level > float(finest))) return finest;  // NaN too
    return level >= float(kShadowFaceMips - 1) ? kShadowFaceMips - 1 : int(level);
}

int finest_mip_for_resolution(int resolution) {
    if (resolution <= 0) return 0;
    int mip = 0;
    while (mip < kShadowFaceMips - 1 && ((kShadowFacePages * kShadowPageTexels) >> (mip + 1)) >= resolution) ++mip;
    return mip;
}

bool face_box_rect(const LightFace& face, Vec3 bmin, Vec3 bmax, FaceRect& out) {
    if (!(bmax.x >= bmin.x && bmax.y >= bmin.y && bmax.z >= bmin.z)) return false;
    const Vec3 p = face.position;
    const Vec3 nearest{std::clamp(p.x, bmin.x, bmax.x), std::clamp(p.y, bmin.y, bmax.y),
                       std::clamp(p.z, bmin.z, bmax.z)};
    const Vec3 gap = nearest - p;
    if (!(dot(gap, gap) <= face.farPlane * face.farPlane)) return false;
    // The corners in the face's own coordinates, against the planes of the pyramid widened by the guard.
    const float limit = face.tanHalf * (1.0f + 2.0f * kShadowFaceGuard);
    float a[8], b[8], w[8];
    int behind = 0, past = 0, left = 0, right = 0, below = 0, above = 0;
    for (int i = 0; i < 8; ++i) {
        const Vec3 c = Vec3{(i & 1) ? bmax.x : bmin.x, (i & 2) ? bmax.y : bmin.y, (i & 4) ? bmax.z : bmin.z} - p;
        a[i] = dot(c, face.right);
        b[i] = dot(c, face.up);
        w[i] = dot(c, face.forward);
        behind += w[i] < face.nearPlane ? 1 : 0;
        past += w[i] > face.farPlane ? 1 : 0;
        left += a[i] < -limit * w[i] ? 1 : 0;
        right += a[i] > limit * w[i] ? 1 : 0;
        below += b[i] < -limit * w[i] ? 1 : 0;
        above += b[i] > limit * w[i] ? 1 : 0;
    }
    if (behind == 8 || past == 8 || left == 8 || right == 8 || below == 8 || above == 8) return false;
    const float lo = -kShadowFaceGuard, hi = 1.0f + kShadowFaceGuard;
    out = {lo, lo, hi, hi};
    if (behind > 0) return true;  // it crosses the plane of the light: the projection says nothing
    FaceRect r{hi, hi, lo, lo};
    for (int i = 0; i < 8; ++i) {
        const float scale = 0.5f / (w[i] * face.tanHalf);
        const float u = a[i] * scale + 0.5f, v = b[i] * scale + 0.5f;
        r.u0 = std::min(r.u0, u);
        r.v0 = std::min(r.v0, v);
        r.u1 = std::max(r.u1, u);
        r.v1 = std::max(r.v1, v);
    }
    out = {std::clamp(r.u0, lo, hi), std::clamp(r.v0, lo, hi), std::clamp(r.u1, lo, hi), std::clamp(r.v1, lo, hi)};
    return true;
}

bool face_in_view(const LightFace& face, const Mat4& viewProj) {
    Vec3 points[5] = {face.position};
    const float reach = face.farPlane * face.tanHalf;
    for (int i = 0; i < 4; ++i)
        points[i + 1] = face.position + face.forward * face.farPlane + face.right * ((i & 1) ? reach : -reach) +
                        face.up * ((i & 2) ? reach : -reach);
    int left = 0, right = 0, below = 0, above = 0, behind = 0;
    for (const Vec3& q : points) {
        const float x = viewProj.at(0, 0) * q.x + viewProj.at(1, 0) * q.y + viewProj.at(2, 0) * q.z + viewProj.at(3, 0);
        const float y = viewProj.at(0, 1) * q.x + viewProj.at(1, 1) * q.y + viewProj.at(2, 1) * q.z + viewProj.at(3, 1);
        const float w = viewProj.at(0, 3) * q.x + viewProj.at(1, 3) * q.y + viewProj.at(2, 3) * q.z + viewProj.at(3, 3);
        left += x < -w ? 1 : 0;
        right += x > w ? 1 : 0;
        below += y < -w ? 1 : 0;
        above += y > w ? 1 : 0;
        behind += w <= 0.0f ? 1 : 0;
    }
    return !(left == 5 || right == 5 || below == 5 || above == 5 || behind == 5);
}

void FaceMask::add(const FaceRect& rect) {
    const int x0 = cell_of(rect.u0), x1 = std::max(cell_of(rect.u1), x0);
    const int y0 = cell_of(rect.v0), y1 = std::max(cell_of(rect.v1), y0);
    for (int y = y0; y <= y1; ++y) rows[std::size_t(y)] |= cell_bits(x0, x1);
}

bool FaceMask::any() const {
    for (const std::uint32_t r : rows)
        if (r) return true;
    return false;
}

bool FaceMask::touches(int mip, int x, int y) const {
    const int n = face_pages(mip);
    if (x < 0 || y < 0 || x >= n || y >= n) return false;
    // A page's guard is at most one cell of the finest grid on each side.
    const int x0 = std::max((x << mip) - 1, 0), x1 = std::min((x + 1) << mip, kShadowFacePages - 1);
    const int y0 = std::max((y << mip) - 1, 0), y1 = std::min((y + 1) << mip, kShadowFacePages - 1);
    const std::uint32_t bits = cell_bits(x0, x1);
    for (int row = y0; row <= y1; ++row)
        if (rows[std::size_t(row)] & bits) return true;
    return false;
}

int dirty_light_pages(ShadowPagePool& pool, std::uint32_t light, std::uint32_t view,
                      const std::array<FaceMask, 6>& masks) {
    int turned = 0;
    const std::vector<ShadowPage>& pages = pool.pages();
    for (int s = 0; s < pool.size(); ++s) {
        const ShadowPage& p = pages[std::size_t(s)];
        if (!p.used || p.dirty || p.key.light != light || p.key.view != view || p.key.face >= 6) continue;
        if (!masks[p.key.face].touches(p.key.level, p.key.x, p.key.y)) continue;
        pool.set_dirty(s);
        ++turned;
    }
    return turned;
}

FaceRect light_rect_uv(const PageRect& rect) {
    const int n = std::max(face_pages(rect.level), 1);
    const float page = 1.0f / float(n), guard = kShadowFaceGuard * page;
    return {float(rect.x) * page - guard, float(rect.y) * page - guard, float(rect.x + rect.w) * page + guard,
            float(rect.y + rect.h) * page + guard};
}

Mat4 light_page_matrix(const LightFace& face, const PageRect& rect, bool zeroToOne, bool isGl) {
    const FaceRect uv = light_rect_uv(rect);
    const Vec3 f = face.forward;
    Mat4 m;
    for (float& v : m.m) v = 0.0f;
    const auto row = [&](int r, Vec3 axis, float constant) {
        m.at(0, r) = axis.x;
        m.at(1, r) = axis.y;
        m.at(2, r) = axis.z;
        m.at(3, r) = constant - dot(axis, face.position);
    };
    // The face's own clip position is (a / tanHalf, b / tanHalf, w); the rectangle u0..u1 of it is stretched to -1..1.
    const float du = uv.u1 - uv.u0, dv = uv.v1 - uv.v0;
    row(0, face.right * (1.0f / (face.tanHalf * du)) + f * ((1.0f - 2.0f * uv.u0) / du - 1.0f), 0.0f);
    row(1, face.up * (1.0f / (face.tanHalf * dv)) + f * ((1.0f - 2.0f * uv.v0) / dv - 1.0f), 0.0f);
    const float n = face.nearPlane, far_ = face.farPlane, span = std::max(far_ - n, 1e-4f);
    if (zeroToOne && !isGl)
        row(2, f * (far_ / span), -far_ * n / span);
    else
        row(2, f * ((far_ + n) / span), -2.0f * far_ * n / span);
    row(3, f, 0.0f);
    return m;
}

void decode_light_marks(std::span<const std::uint32_t> words, std::uint32_t light, std::uint32_t view,
                        std::vector<ShadowPageKey>& out) {
    const std::size_t count = std::min(words.size(), std::size_t(kShadowLightMarkWords));
    for (std::size_t w = 0; w < count; ++w) {
        std::uint32_t bits = words[w];
        while (bits) {
            const int bit = int(w) * 32 + std::countr_zero(bits);
            bits &= bits - 1;
            const int face = bit / kShadowFaceEntries;
            if (face >= 6) break;
            int at = bit - face * kShadowFaceEntries, mip = 0;
            while (at >= face_pages(mip) * face_pages(mip)) at -= face_pages(mip) * face_pages(mip), ++mip;
            const int n = face_pages(mip);
            out.push_back({light, std::uint8_t(mip), std::uint8_t(face), at % n, at / n, view});
        }
    }
}

LightChange light_change(const ShadowLightShape& drawn, const ShadowLightShape& now) {
    if (drawn.cube != now.cube) return LightChange::Jump;
    const DVec3 d{now.position.x - drawn.position.x, now.position.y - drawn.position.y,
                  now.position.z - drawn.position.z};
    const double moved = std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z);
    const float range = std::max(drawn.range, 0.01f);
    const float grown = std::abs(now.range - drawn.range) / range;
    float turned = 0.0f;  // 1 - cos of the angle a spot turned (a point light has no direction)
    float opened = 0.0f;  // degrees
    if (!now.cube) {
        const Vec3 gap = normalize(now.direction) - normalize(drawn.direction);
        turned = 0.5f * dot(gap, gap);
        opened = std::abs(now.spotAngle - drawn.spotAngle);
    }
    // A millimetre and a ten thousandth of a radian are the noise of a floating origin's shift.
    if (moved <= 1e-3 && grown <= 1e-4f && turned <= 5e-9f && opened <= 1e-3f) return LightChange::None;
    const bool jump = !(moved <= double(range) * 0.1 && grown <= 0.2f && turned <= 0.0152f && opened <= 10.0f);
    return jump ? LightChange::Jump : LightChange::Redraw;
}

int pack_face_table(std::span<const FacePage> pages, std::vector<float>& out) {
    int finest = kShadowFaceMips;
    for (const FacePage& p : pages)
        if (int(p.mip) < finest) finest = p.mip;
    if (finest >= kShadowFaceMips) return -1;
    const std::size_t base = out.size();
    const int entries = face_level_offset(finest, kShadowFaceMips);
    out.resize(base + std::size_t((entries + 3) / 4 * 4), 0.0f);
    float* table = out.data() + base;
    for (int mip = kShadowFaceMips - 1; mip >= finest; --mip) {
        float* grid = table + face_level_offset(finest, mip);
        const int n = face_pages(mip);
        if (mip < kShadowFaceMips - 1) {
            const float* parent = table + face_level_offset(finest, mip + 1);
            for (int y = 0; y < n; ++y)
                for (int x = 0; x < n; ++x) grid[y * n + x] = parent[(y / 2) * (n / 2) + x / 2];
        }
        for (const FacePage& p : pages)
            if (p.mip == mip && p.x >= 0 && p.y >= 0 && p.x < n && p.y < n) grid[p.y * n + p.x] = p.value;
    }
    return finest;
}

bool request_before(const ShadowPageKey& a, int rankA, const ShadowPageKey& b, int rankB, int coarsest) {
    const auto group = [&](const ShadowPageKey& k) {
        if (k.light == 0) return int(k.level) >= coarsest ? 0 : 2;
        return int(k.level) >= kShadowFaceMips - 1 ? 1 : 2;
    };
    const int ga = group(a), gb = group(b);
    if (ga != gb) return ga < gb;
    if (rankA != rankB) return rankA < rankB;
    return page_order(a, b);
}

}  // namespace fa::render
