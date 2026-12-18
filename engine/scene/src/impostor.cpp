#include "fa/scene/impostor.h"

#include <algorithm>
#include <array>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/scene/card_cut.h"

namespace fa {

namespace {

float sign_of(float v) { return v < 0.0f ? -1.0f : 1.0f; }

bool inside_project(const std::string& p) {
    if (p.empty() || p[0] == '/' || p[0] == '\\' || (p.size() > 1 && p[1] == ':') || p.find('\\') != std::string::npos)
        return false;
    for (std::size_t from = 0; from <= p.size();) {
        const std::size_t slash = p.find('/', from);
        const std::size_t end = slash == std::string::npos ? p.size() : slash;
        if (p.compare(from, end - from, "..") == 0) return false;
        from = end + 1;
    }
    return true;
}

}  // namespace

const char* impostor_mode_name(ImpostorMode m) {
    return m == ImpostorMode::HemiOctahedral ? "hemiOctahedral" : "octahedral";
}

bool impostor_mode_from_name(const std::string& s, ImpostorMode& out) {
    if (s == "octahedral") {
        out = ImpostorMode::Octahedral;
        return true;
    }
    if (s == "hemiOctahedral") {
        out = ImpostorMode::HemiOctahedral;
        return true;
    }
    return false;
}

namespace {
Vec3 impostor_decode(ImpostorMode mode, float u, float v) {
    float x, y, z;
    if (mode == ImpostorMode::HemiOctahedral) {
        x = (u + v) * 0.5f;
        z = (u - v) * 0.5f;
        y = 1.0f - std::fabs(x) - std::fabs(z);
    } else {
        x = u;
        z = v;
        y = 1.0f - std::fabs(u) - std::fabs(v);
        if (y < 0.0f) {  // the lower half is folded over the corners
            x = (1.0f - std::fabs(v)) * sign_of(u);
            z = (1.0f - std::fabs(u)) * sign_of(v);
        }
    }
    return normalize(Vec3{x, y, z});
}
}  // namespace

Vec3 impostor_direction(ImpostorMode mode, int views, int i, int j) {
    const float last = float(std::max(views - 1, 1));
    return impostor_decode(mode, float(i) / last * 2.0f - 1.0f, float(j) / last * 2.0f - 1.0f);
}

void impostor_encode(ImpostorMode mode, Vec3 d, float& u, float& v) {
    if (mode == ImpostorMode::HemiOctahedral) {
        const float l1 = std::fabs(d.x) + std::fabs(d.z) + std::max(d.y, 0.0f);
        if (!(l1 > 1e-8f)) {
            u = v = 0.0f;
            return;
        }
        const float px = d.x / l1, pz = d.z / l1;
        u = std::clamp(px + pz, -1.0f, 1.0f);
        v = std::clamp(px - pz, -1.0f, 1.0f);
        return;
    }
    const float l1 = std::fabs(d.x) + std::fabs(d.y) + std::fabs(d.z);
    if (!(l1 > 1e-8f)) {
        u = v = 0.0f;
        return;
    }
    float px = d.x / l1, pz = d.z / l1;
    if (d.y < 0.0f) {
        const float qx = (1.0f - std::fabs(pz)) * sign_of(px), qz = (1.0f - std::fabs(px)) * sign_of(pz);
        px = qx;
        pz = qz;
    }
    u = std::clamp(px, -1.0f, 1.0f);
    v = std::clamp(pz, -1.0f, 1.0f);
}

void impostor_basis(Vec3 d, Vec3& right, Vec3& up) {
    const Vec3 ref = std::fabs(d.y) > 0.99f ? Vec3{0, 0, -1} : Vec3{0, 1, 0};
    right = normalize(cross(ref, d));
    up = cross(d, right);
}

ImpostorPick impostor_pick(ImpostorMode mode, int views, Vec3 direction) {
    ImpostorPick out;
    const int n = std::max(views, 2);
    float u, v;
    impostor_encode(mode, direction, u, v);
    const float last = float(n - 1);
    const float gx = std::clamp((u * 0.5f + 0.5f) * last, 0.0f, last);
    const float gy = std::clamp((v * 0.5f + 0.5f) * last, 0.0f, last);
    const int i0 = std::min(int(std::floor(gx)), n - 2), j0 = std::min(int(std::floor(gy)), n - 2);
    const float fx = gx - float(i0), fy = gy - float(j0);
    auto at = [&](int i, int j) { return j * n + i; };
    if (fx + fy < 1.0f) {
        out.frame[0] = at(i0, j0);
        out.frame[1] = at(i0 + 1, j0);
        out.frame[2] = at(i0, j0 + 1);
        out.weight[0] = 1.0f - fx - fy;
        out.weight[1] = fx;
        out.weight[2] = fy;
    } else {
        out.frame[0] = at(i0 + 1, j0 + 1);
        out.frame[1] = at(i0, j0 + 1);
        out.frame[2] = at(i0 + 1, j0);
        out.weight[0] = fx + fy - 1.0f;
        out.weight[1] = 1.0f - fx;
        out.weight[2] = 1.0f - fy;
    }
    return out;
}

// ---- animated atlases (M115.2) ----
ImpostorLayout impostor_layout(int views, int frameSize, int frames) {
    ImpostorLayout l;
    const int n = std::max(frames, 1);
    l.cols = 1;
    while (l.cols * l.cols < n) ++l.cols;  // about square: 12 frames are 4 x 3 sheets
    l.rows = (n + l.cols - 1) / l.cols;
    const long long side = static_cast<long long>(std::max(views, 0)) * std::max(frameSize, 0);
    const long long w = side * l.cols, h = side * l.rows;
    l.width = int(std::min<long long>(w, 1 << 30));
    l.height = int(std::min<long long>(h, 1 << 30));
    return l;
}

std::string impostor_layout_problem(int views, int frameSize, int frames) {
    const long long side = static_cast<long long>(views) * frameSize;
    if (frames <= 1) {
        if (side <= kImpostorMaxAtlas) return {};
        return std::to_string(views) + " views of " + std::to_string(frameSize) + " pixels make " +
               std::to_string(side) + " pixels, more than the " + std::to_string(kImpostorMaxAtlas) +
               " an atlas side may have. Lower the resolution or the views.";
    }
    const ImpostorLayout l = impostor_layout(views, frameSize, frames);
    const long long texels = static_cast<long long>(l.width) * l.height;
    if (l.width <= kImpostorMaxAtlas && l.height <= kImpostorMaxAtlas && texels <= kImpostorMaxAnimatedTexels)
        return {};
    // The biggest sheet that fits, so the message gives a number to use.
    int fit = 0;
    for (int s = side > kImpostorMaxAtlas ? kImpostorMaxAtlas : int(side); s >= views * kImpostorMinFrame; --s) {
        const long long w = static_cast<long long>(s) * l.cols, h = static_cast<long long>(s) * l.rows;
        if (w <= kImpostorMaxAtlas && h <= kImpostorMaxAtlas && w * h <= kImpostorMaxAnimatedTexels) {
            fit = s;
            break;
        }
    }
    std::string text = std::to_string(frames) + " moments of " + std::to_string(views) + " x " + std::to_string(views) +
                       " views of " + std::to_string(frameSize) + " pixels make a picture of " +
                       std::to_string(l.width) + " x " + std::to_string(l.height) + " pixels (" +
                       std::to_string(texels) + " texels), more than an animated atlas may have (" +
                       std::to_string(kImpostorMaxAtlas) + " on a side, " + std::to_string(kImpostorMaxAnimatedTexels) +
                       " texels).";
    if (fit > 0)
        text += " Use a resolution of " + std::to_string(fit) +
                " or less (the side of one sheet of views x views frames), or fewer frames or views.";
    else
        text += " Use fewer frames or views.";
    return text;
}

float impostor_duration(const ImpostorAtlas& a) {
    if (a.frames <= 1 || !(a.fps > 0.0f)) return 0.0f;
    return float(a.loop ? a.frames : a.frames - 1) / a.fps;
}

ImpostorFrameAt impostor_frame_at(const ImpostorAtlas& a, double seconds) {
    ImpostorFrameAt out;
    if (a.frames <= 1 || !(a.fps > 0.0f) || !std::isfinite(seconds)) return out;
    const double n = double(a.frames);
    double pos = seconds * double(a.fps);
    if (a.loop) {
        pos -= std::floor(pos / n) * n;  // 0 <= pos < n, also for a negative time
        if (!(pos < n)) pos = 0.0;
    } else {
        pos = std::clamp(pos, 0.0, n - 1.0);
    }
    int f0 = std::clamp(int(std::floor(pos)), 0, a.frames - 1);
    double frac = pos - double(f0);
    int f1 = f0 + 1;
    if (f1 >= a.frames) f1 = a.loop ? 0 : a.frames - 1;
    if (!(frac >= 1.0 / 64.0) || f1 == f0) frac = 0.0;
    out.frame0 = f0;
    out.frame1 = f1;
    out.blend = float(frac);
    return out;
}

// ---- the silhouette polygons (M111.4b) ----
namespace {

using P2 = std::array<double, 2>;

double cross2(const P2& o, const P2& a, const P2& b) {
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
}

// The convex hull, counter-clockwise (y up), no collinear points. Andrew's monotone chain on the sorted points: deterministic.
std::vector<P2> convex_hull(std::vector<P2> pts) {
    std::sort(pts.begin(), pts.end());
    pts.erase(std::unique(pts.begin(), pts.end()), pts.end());
    if (pts.size() < 3) return pts;
    std::vector<P2> h(pts.size() * 2);
    std::size_t k = 0;
    for (std::size_t i = 0; i < pts.size(); ++i) {
        while (k >= 2 && cross2(h[k - 2], h[k - 1], pts[i]) <= 0.0) --k;
        h[k++] = pts[i];
    }
    for (std::size_t i = pts.size() - 1, t = k + 1; i > 0; --i) {
        while (k >= t && cross2(h[k - 2], h[k - 1], pts[i - 1]) <= 0.0) --k;
        h[k++] = pts[i - 1];
    }
    h.resize(k - 1);
    return h;
}

double polygon_area(const std::vector<P2>& p) {
    double a = 0.0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const P2& u = p[i];
        const P2& v = p[(i + 1) % p.size()];
        a += u[0] * v[1] - v[0] * u[1];
    }
    return 0.5 * a;
}

// A convex polygon cut to the square |x|, |y| <= lim (Sutherland-Hodgman against its four sides).
std::vector<P2> clip_to_square(std::vector<P2> poly, double lim) {
    for (int side = 0; side < 4 && !poly.empty(); ++side) {
        const int axis = side & 1;
        const double sgn = side < 2 ? 1.0 : -1.0;
        auto dist = [&](const P2& p) { return lim - sgn * p[std::size_t(axis)]; };  // >= 0 inside
        std::vector<P2> out;
        for (std::size_t i = 0; i < poly.size(); ++i) {
            const P2& a = poly[i];
            const P2& b = poly[(i + 1) % poly.size()];
            const double da = dist(a), db = dist(b);
            if (da >= 0.0) out.push_back(a);
            if ((da >= 0.0) != (db >= 0.0)) {
                const double t = da / (da - db);
                out.push_back({a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t});
            }
        }
        poly.swap(out);
    }
    // consecutive duplicates (a corner of the square that is a vertex of the polygon)
    std::vector<P2> clean;
    for (const P2& p : poly)
        if (clean.empty() || std::fabs(p[0] - clean.back()[0]) > 1e-12 || std::fabs(p[1] - clean.back()[1]) > 1e-12)
            clean.push_back(p);
    if (clean.size() > 1 && std::fabs(clean.front()[0] - clean.back()[0]) <= 1e-12 &&
        std::fabs(clean.front()[1] - clean.back()[1]) <= 1e-12)
        clean.pop_back();
    return clean;
}

// Removes one vertex of a convex polygon by replacing the edge i -> i+1 with the corner of its two neighbours' lines: the polygon only
// grows, by the least area of all the edges whose neighbours meet beyond the edge. False when no edge qualifies (a triangle, or
// neighbours that diverge).
bool drop_one_vertex(std::vector<P2>& p) {
    const std::size_t n = p.size();
    if (n <= 3) return false;
    double best = 0.0;
    std::size_t bestAt = n;
    P2 bestX{};
    for (std::size_t i = 0; i < n; ++i) {
        const P2& a = p[(i + n - 1) % n];
        const P2& b = p[i];
        const P2& c = p[(i + 1) % n];
        const P2& d = p[(i + 2) % n];
        const P2 e1{b[0] - a[0], b[1] - a[1]}, e2{d[0] - c[0], d[1] - c[1]};
        const double den = e1[0] * e2[1] - e1[1] * e2[0];
        if (std::fabs(den) < 1e-15) continue;
        const P2 ac{c[0] - a[0], c[1] - a[1]};
        const double t = (ac[0] * e2[1] - ac[1] * e2[0]) / den;
        const double s = (ac[0] * e1[1] - ac[1] * e1[0]) / den;
        if (!(t > 1.0) || !(s < 0.0)) continue;
        const P2 x{a[0] + e1[0] * t, a[1] + e1[1] * t};
        const double added = 0.5 * std::fabs(cross2(b, x, c));
        if (bestAt == n || added < best) {
            best = added;
            bestAt = i;
            bestX = x;
        }
    }
    if (bestAt == n) return false;
    std::vector<P2> out;
    for (std::size_t k = 0; k < n; ++k) {
        if (k == bestAt)
            out.push_back(bestX);
        else if (k != (bestAt + 1) % n)
            out.push_back(p[k]);
    }
    p.swap(out);
    return true;
}

std::vector<P2> bounding_box(const std::vector<P2>& p) {
    double x0 = 1e300, y0 = 1e300, x1 = -1e300, y1 = -1e300;
    for (const P2& q : p) {
        x0 = std::min(x0, q[0]);
        x1 = std::max(x1, q[0]);
        y0 = std::min(y0, q[1]);
        y1 = std::max(y1, q[1]);
    }
    return {{x0, y0}, {x1, y0}, {x1, y1}, {x0, y1}};
}

// A convex polygon reduced to `budget` vertices by steps that only add area (the bounding box when none is left); `lim` > 0 keeps it inside
// the square |x|, |y| <= lim after every step.
std::vector<P2> reduce_to_budget(std::vector<P2> poly, int budget, double lim) {
    if (lim > 0.0) poly = clip_to_square(poly, lim);
    for (int guard = 0; guard < 512 && int(poly.size()) > budget; ++guard) {
        if (!drop_one_vertex(poly)) {
            poly = bounding_box(poly);
            break;
        }
        if (lim > 0.0) poly = clip_to_square(poly, lim);
    }
    if (int(poly.size()) > budget) {
        poly = bounding_box(poly);
        if (lim > 0.0) poly = clip_to_square(poly, lim);
    }
    return poly;
}

double round4(double v) { return std::round(v * 1e4) / 1e4; }

// What the card can differ from a frame by, over the directions between the frames (the camera's axes are impostor_basis of its direction:
// no roll). B = the frame's right / up axes against the camera's: it maps a point of the card to the frame's picture plane
// (shaders/impostor.glsl fa_i_add), so B^-1 maps the frame's silhouette to the card, and growth = the largest |B^-1 - I| (spectral norm).
// The frames differ from the card more and more toward the vertical (the azimuth between neighbouring frames grows, and the poles use another
// reference for the basis), so `maxUp` is the largest |y| of the camera's direction the polygon is made for: the first |y| (from the horizon
// up) where the growth passes kEtaCap, less a margin. The card is the whole quad above it. 1 = no limit; `eta` is the worst growth below it.
struct CardFrameGrowth {
    double eta = 0.0;
    double maxUp = 1.0;
};

CardFrameGrowth card_frame_growth(const ImpostorAtlas& a) {
    const int n = a.views;
    const double last = double(n - 1);
    constexpr int kSteps = 6;
    constexpr float kPoleY = 0.99f;  // impostor_basis: |y| above it uses the other reference
    constexpr double kEtaCap =
        0.25;  // the polygon is for the directions where the frames differ from the card by less than this
    struct Sample {
        double up, eta;
    };
    std::vector<Sample> samples;
    for (int j0 = 0; j0 < n - 1; ++j0)
        for (int i0 = 0; i0 < n - 1; ++i0)
            for (int sy = 0; sy <= kSteps; ++sy)
                for (int sx = 0; sx <= kSteps; ++sx) {
                    const float u = float((double(i0) + double(sx) / kSteps) / last * 2.0 - 1.0);
                    const float v = float((double(j0) + double(sy) / kSteps) / last * 2.0 - 1.0);
                    const Vec3 dc = impostor_decode(a.mode, u, v);
                    if (a.mode == ImpostorMode::HemiOctahedral && dc.y < -1e-6f)
                        continue;  // below the horizon: the card is a quad
                    Vec3 rc, uc;
                    impostor_basis(dc, rc, uc);
                    const ImpostorPick pick = impostor_pick(a.mode, n, dc);
                    Sample s{std::fabs(double(dc.y)), 0.0};
                    for (int k = 0; k < 3; ++k) {
                        const Vec3 df = impostor_direction(a.mode, n, pick.frame[k] % n, pick.frame[k] / n);
                        Vec3 rf, uf;
                        impostor_basis(df, rf, uf);
                        const double b00 = dot(rf, rc), b01 = dot(rf, uc), b10 = dot(uf, rc), b11 = dot(uf, uc);
                        const double det = b00 * b11 - b01 * b10;
                        if (!(std::fabs(det) > 1e-3) || std::fabs(df.y) > kPoleY || s.up > kPoleY) {
                            s.eta =
                                1e3;  // a frame turned to the side, or the turned basis of the poles: no polygon is safe
                            break;
                        }
                        const double m00 = b11 / det - 1.0, m01 = -b01 / det, m10 = -b10 / det, m11 = b00 / det - 1.0;
                        const double p = m00 * m00 + m10 * m10, q = m01 * m01 + m11 * m11, r = m00 * m01 + m10 * m11;
                        const double lambda = 0.5 * ((p + q) + std::sqrt((p - q) * (p - q) + 4.0 * r * r));
                        s.eta = std::max(s.eta, std::sqrt(lambda));
                    }
                    samples.push_back(s);
                }
    // From the horizon up: the polygon holds while the running worst growth stays under the cap.
    std::sort(samples.begin(), samples.end(), [](const Sample& x, const Sample& y) { return x.up < y.up; });
    CardFrameGrowth out;
    for (const Sample& s : samples) {
        if (s.eta > kEtaCap) {
            out.maxUp = std::max(s.up - 0.02, 0.0);
            break;
        }
        out.eta = std::max(out.eta, s.eta);
    }
    return out;
}

}  // namespace

std::vector<float> impostor_frame_polygon(const std::uint8_t* rgba, int size, int frameSize, int i, int j, int budget) {
    std::vector<float> out;
    if (!rgba || frameSize < 1 || i < 0 || j < 0 || (i + 1) * frameSize > size || (j + 1) * frameSize > size)
        return out;
    CardCutParams params;
    params.alpha = 128;
    params.budget = std::clamp(budget, kCardCutMinBudget, kImpostorMaxCutBudget);
    params.strips = 1;
    const int x0 = i * frameSize, y0 = j * frameSize;
    auto cut = cut_card(rgba, size, size, params, x0, y0, x0 + frameSize, y0 + frameSize);
    if (!cut.ok() || cut->empty()) return out;
    std::vector<P2> pts;
    const double fs = double(frameSize);
    for (std::size_t k = 0; k < cut->vertex_count(); ++k)
        pts.push_back({2.0 * (double(cut->positions[k * 2]) - x0) / fs - 1.0,
                       1.0 - 2.0 * (double(cut->positions[k * 2 + 1]) - y0) / fs});
    std::vector<P2> poly = reduce_to_budget(convex_hull(std::move(pts)), params.budget, 1.0);
    // A frame whose visible pixels are one point or one line (the hull has fewer than 3 vertices) is written as the whole frame: a polygon of
    // 1 or 2 vertices is not one (impostor_from_json refuses it and the whole atlas with it), and the quad of the frame is always safe.
    if (poly.size() < 3) poly = {{-1.0, -1.0}, {1.0, -1.0}, {1.0, 1.0}, {-1.0, 1.0}};
    for (const P2& p : poly) {
        out.push_back(float(std::clamp(round4((p[0] + 1.0) * 0.5), 0.0, 1.0)));
        out.push_back(float(std::clamp(round4((1.0 - p[1]) * 0.5), 0.0, 1.0)));
    }
    return out;
}

ImpostorCardCut impostor_card_cut(const ImpostorAtlas& a) {
    ImpostorCardCut result;
    if (a.cutBudget <= 0 || a.views < kImpostorMinViews || a.cut.size() != std::size_t(a.views) * std::size_t(a.views))
        return result;
    std::vector<P2> pts;
    for (const std::vector<float>& poly : a.cut)
        for (std::size_t k = 0; k + 1 < poly.size(); k += 2)
            pts.push_back({2.0 * double(poly[k]) - 1.0, 1.0 - 2.0 * double(poly[k + 1])});
    if (pts.size() < 3) return result;
    const std::vector<P2> hull = convex_hull(std::move(pts));
    if (hull.size() < 3) return result;
    // (1) the filtering: a pixel of bilinear reach, and half a texel of the coarsest mip level the shader reads
    const int maxLod = std::max(std::min(3, int(std::floor(det::f64::log2(double(std::max(a.frameSize, 1))))) - 1), 0);
    const double padK = 2.0 * (1.0 + 0.5 * double(1 << maxLod)) / double(std::max(a.frameSize, 1));
    // (2) the axes: a point x of a frame's polygon can sit at x + (growth) * |x| on the card
    const double rollMargin =
        2.0 * det::f64::sin(double(kImpostorCutRollDegrees) * 0.5 * 3.14159265358979323846 / 180.0);
    const CardFrameGrowth frames = card_frame_growth(a);
    const double eta = frames.eta;
    result.maxUp = float(frames.maxUp);
    if (frames.maxUp < 0.3)
        return result;  // only the cameras near the horizon would have the polygon: not worth a second mesh
    // The card is in the camera's plane, a frame in the plane across the line to the model: at the angle `tilt` off the view axis the card
    // shows the frame stretched by 1 / cos(tilt) along one direction, and its axes are turned by about tilt^2 / 2 against the frames'.
    const double tilt = double(kImpostorCutTiltDegrees) * 3.14159265358979323846 / 180.0;
    const double tiltMargin = 1.0 / det::f64::cos(tilt) - 1.0 + 0.5 * tilt * tilt;
    const double growth = eta + (rollMargin + tiltMargin) * (1.0 + eta);
    std::vector<P2> grown;
    for (const P2& p : hull) {
        const double m = padK + growth * std::sqrt(p[0] * p[0] + p[1] * p[1]);
        for (int c = 0; c < 4; ++c) grown.push_back({p[0] + ((c & 1) ? m : -m), p[1] + ((c & 2) ? m : -m)});
    }
    std::vector<P2> poly =
        reduce_to_budget(convex_hull(std::move(grown)), std::max(a.cutBudget, kCardCutMinBudget), 1.0);
    result.growth = float(std::min(growth, 1.0e3));
    if (poly.size() < 3) return result;
    const double fraction = polygon_area(poly) / 4.0;
    result.areaFraction = float(fraction);
    if (!(fraction < 0.97)) {
        result.areaFraction = 1.0f;
        return result;
    }
    for (const P2& p : poly) {
        result.polygon.push_back(float(p[0]));
        result.polygon.push_back(float(p[1]));
    }
    return result;
}

Json impostor_to_json(const ImpostorAtlas& a) {
    Json j = Json::object();
    j["format"] = kImpostorFormat;
    j["mode"] = impostor_mode_name(a.mode);
    j["views"] = a.views;
    j["frameSize"] = a.frameSize;
    j["albedo"] = a.albedo;
    j["normal"] = a.normal;
    j["center"] = Json::array({a.center.x, a.center.y, a.center.z});
    j["radius"] = a.radius;
    if (!a.source.empty()) j["source"] = a.source;
    if (a.frames > 1) {  // a static atlas's file has none of these keys, so it is the bytes it always was
        j["frames"] = a.frames;
        j["fps"] = round4(double(a.fps));
        if (!a.clip.empty()) j["clip"] = a.clip;
        j["loop"] = a.loop;
    }
    if (a.cutBudget > 0 && a.cut.size() == std::size_t(a.views) * std::size_t(a.views)) {
        j["cutBudget"] = a.cutBudget;
        Json frames = Json::array();
        for (const std::vector<float>& poly : a.cut) {
            Json one = Json::array();
            for (float f : poly)
                one.push_back(round4(double(
                    f)));  // the file holds 4 decimals, not the double of the float (a big atlas is 1.5 MB otherwise)
            frames.push_back(one);
        }
        j["cut"] = frames;
    }
    return j;
}

Result<ImpostorAtlas> impostor_from_json(const Json& j, const std::string& name) {
    auto bad = [&](const std::string& pointer, const std::string& what, const std::string& hint) {
        return make_error(name + pointer + ": " + what, hint);
    };
    const std::string again = "Bake the impostor again with model.bake_impostor; do not edit this file by hand.";
    if (!j.is_object()) return bad("", "is not a JSON object.", again);
    if (!j.contains("format") || !j["format"].is_string() || j["format"].get<std::string>() != kImpostorFormat)
        return bad("/format", std::string("is missing or not \"") + kImpostorFormat + "\".",
                   "The file is not an impostor of this engine version. " + again);
    ImpostorAtlas a;
    const std::string mode = j.contains("mode") && j["mode"].is_string() ? j["mode"].get<std::string>() : std::string();
    if (!impostor_mode_from_name(mode, a.mode))
        return bad("/mode", "is \"" + mode + "\", not \"octahedral\" or \"hemiOctahedral\".", again);
    auto integer = [&](const char* key, int lo, int hi, int& out) -> Result<bool> {
        const std::string pointer = std::string("/") + key;
        if (!j.contains(key) || !j[key].is_number_integer())
            return bad(pointer, "is missing or not a whole number.", again);
        const long long v = j[key].get<long long>();
        if (v < lo || v > hi)
            return bad(pointer,
                       "is " + std::to_string(v) + ", outside " + std::to_string(lo) + ".." + std::to_string(hi) + ".",
                       again);
        out = int(v);
        return true;
    };
    if (auto r = integer("views", kImpostorMinViews, kImpostorMaxViews, a.views); !r.ok()) return r.error();
    if (auto r = integer("frameSize", kImpostorMinFrame, kImpostorMaxAtlas, a.frameSize); !r.ok()) return r.error();
    if (static_cast<long long>(a.views) * a.frameSize > kImpostorMaxAtlas)
        return bad("/frameSize",
                   "times /views is " + std::to_string(static_cast<long long>(a.views) * a.frameSize) +
                       " pixels, more than the " + std::to_string(kImpostorMaxAtlas) + " an atlas side may have.",
                   again);
    // The animation (M115.2): optional; a file without /frames is a static atlas.
    if (j.contains("frames") && !j["frames"].is_null()) {
        if (auto r = integer("frames", 1, kImpostorMaxFrames, a.frames); !r.ok()) return r.error();
        if (a.frames > 1) {
            if (!j.contains("fps") || !j["fps"].is_number() || !std::isfinite(j["fps"].get<double>()) ||
                !(j["fps"].get<double>() > 0.0) || j["fps"].get<double>() > 1000.0)
                return bad("/fps", "is missing or not a number of frames per second above 0 and at most 1000.", again);
            a.fps = j["fps"].get<float>();
            if (j.contains("loop") && !j["loop"].is_null()) {
                if (!j["loop"].is_boolean()) return bad("/loop", "is not true or false.", again);
                a.loop = j["loop"].get<bool>();
            }
            a.clip = j.contains("clip") && j["clip"].is_string() ? j["clip"].get<std::string>() : std::string();
            if (const std::string why = impostor_layout_problem(a.views, a.frameSize, a.frames); !why.empty())
                return bad("/frames", why, again);
        }
    }
    for (const char* key : {"albedo", "normal"}) {
        const std::string pointer = std::string("/") + key;
        if (!j.contains(key) || !j[key].is_string() || !inside_project(j[key].get<std::string>()))
            return bad(pointer, "is missing or not a path inside the project.", again);
        (key[0] == 'a' ? a.albedo : a.normal) = j[key].get<std::string>();
    }
    if (!j.contains("center") || !j["center"].is_array() || j["center"].size() != 3)
        return bad("/center", "is missing or not [x, y, z].", again);
    float c[3];
    for (int k = 0; k < 3; ++k) {
        const Json& e = j["center"][std::size_t(k)];
        if (!e.is_number() || !std::isfinite(e.get<double>()) || std::fabs(e.get<double>()) > 1e7)
            return bad("/center/" + std::to_string(k), "is not a finite number.", again);
        c[k] = e.get<float>();
    }
    a.center = {c[0], c[1], c[2]};
    if (!j.contains("radius") || !j["radius"].is_number() || !std::isfinite(j["radius"].get<double>()) ||
        !(j["radius"].get<double>() > 0.0) || j["radius"].get<double>() > 1e7)
        return bad("/radius", "is missing or not a positive number of metres.", again);
    a.radius = j["radius"].get<float>();
    a.source = j.contains("source") && j["source"].is_string() ? j["source"].get<std::string>() : std::string();
    // The silhouettes (M111.4b): a file baked before them has none and its cards stay quads.
    if (j.contains("cutBudget") && !j["cutBudget"].is_null()) {
        if (auto r = integer("cutBudget", 0, kImpostorMaxCutBudget, a.cutBudget); !r.ok()) return r.error();
        if (a.cutBudget > 0 && a.frames > 1)
            return bad("/cutBudget",
                       "is " + std::to_string(a.cutBudget) + ", but an animated atlas (/frames " +
                           std::to_string(a.frames) + ") has no silhouette polygons: its cards are whole quads.",
                       again);
        if (a.cutBudget > 0) {
            const std::size_t frames = std::size_t(a.views) * std::size_t(a.views);
            if (!j.contains("cut") || !j["cut"].is_array() || j["cut"].size() != frames)
                return bad("/cut",
                           "is missing or does not have one polygon for each of the " + std::to_string(frames) +
                               " frames (views x views), though /cutBudget is " + std::to_string(a.cutBudget) + ".",
                           again);
            a.cut.resize(frames);
            for (std::size_t f = 0; f < frames; ++f) {
                const Json& poly = j["cut"][f];
                const std::string at = "/cut/" + std::to_string(f);
                if (!poly.is_array() || poly.size() % 2 != 0 || poly.size() > std::size_t(a.cutBudget) * 2)
                    return bad(at,
                               "is not a list of u, v pairs with at most " + std::to_string(a.cutBudget) +
                                   " vertices (/cutBudget).",
                               again);
                if (!poly.empty() && poly.size() < 6) return bad(at, "has fewer than 3 vertices.", again);
                for (std::size_t k = 0; k < poly.size(); ++k) {
                    const Json& e = poly[k];
                    if (!e.is_number() || !std::isfinite(e.get<double>()) || e.get<double>() < 0.0 ||
                        e.get<double>() > 1.0)
                        return bad(at + "/" + std::to_string(k), "is not a number from 0 to 1 (a place in the frame).",
                                   again);
                    a.cut[f].push_back(e.get<float>());
                }
            }
        }
    }
    return a;
}

}  // namespace fa
