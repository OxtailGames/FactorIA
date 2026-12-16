#include "spline_tool_model.h"

#include <algorithm>
#include <cmath>

namespace fa::editor {

namespace {

// A number for the file: rounded to 4 decimals as a double, so 0.1f is written 0.1 and not 0.10000000149011612.
double r4(float v) { return std::round(double(v) * 10000.0) / 10000.0; }

Json vec_json(Vec3 v, bool twoD) {
    if (twoD) return Json::array({r4(v.x), r4(v.y)});
    return Json::array({r4(v.x), r4(v.y), r4(v.z)});
}

Vec3 flat(Vec3 v, bool twoD) { return twoD ? Vec3{v.x, v.y, 0.0f} : v; }

float dist_to_segment(Vec2 p, Vec2 a, Vec2 b, float& t) {
    const Vec2 ab = b - a;
    const float l2 = dot(ab, ab);
    t = l2 > 1e-12f ? std::clamp(dot(p - a, ab) / l2, 0.0f, 1.0f) : 0.0f;
    return length(p - (a + ab * t));
}

struct D3 {
    double x = 0, y = 0, z = 0;
};
D3 lerp3(const double (&a)[3], const double (&b)[3], double t) {
    return {a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t};
}
D3 lerp3(D3 a, D3 b, double t) { return {a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t}; }
Vec3 to_vec3(D3 d) { return {float(d.x), float(d.y), float(d.z)}; }

const char* mode_name(SplineMode m) {
    switch (m) {
        case SplineMode::Bezier: return "bezier";
        case SplineMode::Corner: return "corner";
        default: return "smooth";
    }
}

void write_mode(Json& entry, SplineMode m) {
    if (m == SplineMode::Smooth)
        entry.erase("mode");
    else
        entry["mode"] = mode_name(m);
}

}  // namespace

bool spline_points_editable(const Json& points, float defaultWidth) {
    if (!points.is_array() || points.size() > std::size_t(kSplineMaxPoints)) return false;
    return spline_points_from_json(points, defaultWidth).size() == points.size();
}

SplineHandles spline_effective_handles(const SplineCurve& c, std::size_t i) {
    SplineHandles h;
    const std::size_t n = c.pointCount, spans = c.spans.size();
    if (n < 2 || i >= n || spans == 0) return h;
    if (i < spans) {
        const SplineSpan& s = c.spans[i];
        h.hasOut = true;
        h.out = {float(s.c1[0] - s.p0[0]), float(s.c1[1] - s.p0[1]), float(s.c1[2] - s.p0[2])};
    }
    if (i > 0 || c.closed) {
        const SplineSpan& s = c.spans[i > 0 ? i - 1 : spans - 1];
        h.hasIn = true;
        h.in = {float(s.c2[0] - s.p3[0]), float(s.c2[1] - s.p3[1]), float(s.c2[2] - s.p3[2])};
    }
    return h;
}

SplinePolyline spline_polyline(const SplineCurve& c, int pieces) {
    SplinePolyline out;
    out.closed = c.closed;
    out.length = c.length;
    if (c.pointCount == 0) return out;
    if (c.table.empty() || !(c.length > 0.0)) {
        const SplineSample s = spline_sample(c, 0.0);
        out.pos.push_back(s.position);
        out.right.push_back(s.right);
        out.width.push_back(s.width);
        out.distance.push_back(0.0);
        return out;
    }
    const double step = std::max(c.length / double(std::max(pieces, 1)), 1e-3);
    for (const SplineSample& s : spline_samples_uniform(c, step)) {
        out.pos.push_back(s.position);
        out.right.push_back(s.right);
        out.width.push_back(s.width);
        out.distance.push_back(s.distance);
    }
    return out;
}

SplineScreen spline_screen_layout(const SplineCurve& c, const SplinePolyline& poly, int selected,
                                  const std::function<Vec3(Vec3)>& toWorld, const ProjectFn& project,
                                  const std::function<bool(Vec3)>& visible) {
    SplineScreen s;
    s.closed = poly.closed;
    s.length = poly.length;
    auto proj = [&](Vec3 local, Vec2& at) {
        const Vec3 w = toWorld ? toWorld(local) : local;
        at = project(w);
        return !visible || visible(w);
    };
    s.curve.resize(poly.pos.size());
    s.curveOk.resize(poly.pos.size());
    for (std::size_t i = 0; i < poly.pos.size(); ++i) s.curveOk[i] = proj(poly.pos[i], s.curve[i]) ? 1 : 0;
    s.curveDistance = poly.distance;
    s.points.resize(c.points.size());
    s.pointOk.resize(c.points.size());
    for (std::size_t i = 0; i < c.points.size(); ++i)
        s.pointOk[i] = proj(flat(c.points[i].position, c.twoD), s.points[i]) ? 1 : 0;
    for (std::size_t i = 0; i < c.points.size(); ++i) {
        if (int(i) != selected && c.points[i].mode != SplineMode::Bezier) continue;
        const SplineHandles h = spline_effective_handles(c, i);
        const Vec3 base = flat(c.points[i].position, c.twoD);
        for (int side = 0; side < 2; ++side) {
            const bool out = side == 1;
            if (out ? !h.hasOut : !h.hasIn) continue;
            SplineScreen::Tangent t;
            t.point = int(i);
            t.out = out;
            t.ok = proj(base + flat(out ? h.out : h.in, c.twoD), t.at);
            s.tangents.push_back(t);
        }
    }
    return s;
}

SplineHit spline_curve_hit(const std::vector<Vec2>& curve, const std::vector<char>& ok,
                           const std::vector<double>& distance, bool closed, double length, Vec2 mouse, float tolPx) {
    SplineHit best;
    const std::size_t n = curve.size();
    if (n == 0 || ok.size() != n) return best;
    const std::size_t pieces = (closed && n > 1) ? n : n - 1;
    float bestD = tolPx;
    for (std::size_t i = 0; i < pieces; ++i) {
        const std::size_t j = (i + 1) % n;
        if (!ok[i] || !ok[j]) continue;
        float t = 0;
        const float d = dist_to_segment(mouse, curve[i], curve[j], t);
        if (d > bestD) continue;
        bestD = d;
        best.kind = SplineHitKind::Curve;
        best.index = int(i);
        best.t = t;
        best.distancePx = d;
        const double d0 = i < distance.size() ? distance[i] : 0.0;
        const double d1 = j == 0 ? length : (j < distance.size() ? distance[j] : length);
        best.distance = d0 + (d1 - d0) * double(t);
    }
    return best;
}

SplineHit spline_hit(const SplineScreen& s, Vec2 mouse, float tolPx) {
    SplineHit best;
    float bestD = tolPx;
    for (std::size_t i = 0; i < s.points.size(); ++i) {
        if (!s.pointOk[i]) continue;
        const float d = length(mouse - s.points[i]);
        if (d <= bestD) {  // a point wins a tie with a handle laid over it
            bestD = d;
            best.kind = SplineHitKind::Point;
            best.index = int(i);
            best.distancePx = d;
        }
    }
    for (const SplineScreen::Tangent& t : s.tangents) {
        if (!t.ok) continue;
        const float d = length(mouse - t.at);
        if (d < bestD) {
            bestD = d;
            best.kind = t.out ? SplineHitKind::TangentOut : SplineHitKind::TangentIn;
            best.index = t.point;
            best.distancePx = d;
        }
    }
    if (best) return best;
    return spline_curve_hit(s.curve, s.curveOk, s.curveDistance, s.closed, s.length, mouse, tolPx);
}

Vec3 spline_drag_world(const ProjectFn& project, Vec3 startWorld, Vec3 planeStart, Vec3 planeNow, Vec3 axisDir,
                       Vec2 mouseStart, Vec2 mouseNow, bool twoD) {
    if (length(axisDir) > 0.5f)
        return startWorld + axisDir * axis_drag_distance(project, startWorld, axisDir, mouseStart, mouseNow);
    Vec3 w = startWorld + (planeNow - planeStart);
    if (twoD) w.z = startWorld.z;
    return w;
}

void spline_select_owner(int& selected, std::string& owner, const std::string& id) {
    if (owner == id) return;
    owner = id;
    selected = -1;
}

std::string spline_not_editable_text() {
    return "Spline.points has an entry with no usable position or more than " + std::to_string(kSplineMaxPoints) +
           " entries: fix it in the Inspector, the tool does not edit it. While \"Edit points in the viewport\" is on "
           "the transform "
           "gizmos stay off: untick it, or press P (or W / E / R / Q) with the pointer over the viewport, to move the "
           "whole entity.";
}

Json spline_set_position(const Json& points, std::size_t i, Vec3 local, bool twoD) {
    Json r = points;
    if (!r.is_array() || i >= r.size() || !r[i].is_object()) return r;
    r[i]["position"] = vec_json(local, twoD);
    return r;
}

Json spline_set_tangent(const Json& points, const SplineHandles& start, std::size_t i, bool out, Vec3 offset,
                        bool breakSymmetry, bool twoD) {
    Json r = points;
    if (!r.is_array() || i >= r.size() || !r[i].is_object()) return r;
    offset = flat(offset, twoD);
    const bool hasOther = out ? start.hasIn : start.hasOut;
    const Vec3 other0 = out ? start.in : start.out;
    Vec3 other = other0;
    if (!breakSymmetry && hasOther) {
        const float len0 = length(other0);
        const float lenOff = length(offset);
        // Opposite to the dragged handle, with the length the other one had (the dragged one's when it had none).
        if (lenOff > 1e-6f) other = -(offset / lenOff) * (len0 > 1e-4f ? len0 : lenOff);
    }
    Json& e = r[i];
    e["mode"] = "bezier";
    e[out ? "tangentOut" : "tangentIn"] = vec_json(offset, twoD);
    if (hasOther) e[out ? "tangentIn" : "tangentOut"] = vec_json(flat(other, twoD), twoD);
    return r;
}

SplineMode spline_next_mode(SplineMode m) {
    switch (m) {
        case SplineMode::Smooth: return SplineMode::Bezier;
        case SplineMode::Bezier: return SplineMode::Corner;
        default: return SplineMode::Smooth;
    }
}

Json spline_set_mode(const Json& points, const SplineCurve& curve, std::size_t i, SplineMode mode, bool twoD) {
    Json r = points;
    if (!r.is_array() || i >= r.size() || !r[i].is_object()) return r;
    Json& e = r[i];
    if (mode == SplineMode::Bezier) {
        const SplineHandles h = spline_effective_handles(curve, i);
        e["mode"] = "bezier";
        e["tangentIn"] = vec_json(flat(h.in, twoD), twoD);
        e["tangentOut"] = vec_json(flat(h.out, twoD), twoD);
    } else {
        e.erase("tangentIn");
        e.erase("tangentOut");
        write_mode(e, mode);
    }
    return r;
}

Json spline_insert_at(const Json& points, const SplineCurve& c, double distance, bool twoD, int* newIndex) {
    Json r = points;
    if (newIndex) *newIndex = -1;
    const std::size_t n = c.pointCount;
    if (!r.is_array() || n < 2 || c.table.size() < 2 || r.size() != n || n >= std::size_t(kSplineMaxPoints)) return r;
    // The span and the parameter at `distance`: the table entry before it and the next one (as spline_sample does).
    const double d = std::clamp(std::isfinite(distance) ? distance : 0.0, 0.0, c.length);
    std::size_t lo = 0, hi = c.table.size();
    while (lo < hi) {
        const std::size_t mid = lo + (hi - lo) / 2;
        if (c.table[mid].dist > d)
            hi = mid;
        else
            lo = mid + 1;
    }
    std::size_t k = lo == 0 ? 0 : lo - 1;
    if (k + 1 >= c.table.size()) k = c.table.size() - 2;
    const SplineTableEntry& e0 = c.table[k];
    const SplineTableEntry& e1 = c.table[k + 1];
    const double den = e1.dist - e0.dist;
    const double f = den > 1e-15 ? std::clamp((d - e0.dist) / den, 0.0, 1.0) : 0.0;
    const double t1 = e1.span == e0.span ? e1.t : 1.0;
    const double t = std::clamp(e0.t + f * (t1 - e0.t), 0.0, 1.0);
    const std::size_t a = e0.span, b = (a + 1) % n;
    const SplineSpan& sp = c.spans[a];
    const SplineMode ma = c.points[a].mode, mb = c.points[b].mode;

    // de Casteljau: the span split at t into (p0, q0, r0, S) and (S, r1, q2, p3)
    const D3 q0 = lerp3(sp.p0, sp.c1, t), q1 = lerp3(sp.c1, sp.c2, t), q2 = lerp3(sp.c2, sp.p3, t);
    const D3 r0 = lerp3(q0, q1, t), r1 = lerp3(q1, q2, t);
    const D3 s = lerp3(r0, r1, t);
    const Vec3 S = flat(to_vec3(s), twoD);

    Json entry = Json::object();
    entry["position"] = vec_json(S, twoD);
    const SplineSample at = spline_sample(c, d);
    if (std::fabs(at.roll) > 1e-3f && !twoD) entry["roll"] = r4(at.roll);
    if (r[a].contains("width") || r[b].contains("width")) entry["width"] = r4(at.width);

    auto off = [&](D3 handle, D3 base) {
        return flat(Vec3{float(handle.x - base.x), float(handle.y - base.y), float(handle.z - base.z)}, twoD);
    };
    if (ma == SplineMode::Corner && mb == SplineMode::Corner) {
        entry["mode"] = "corner";
    } else if (ma == SplineMode::Smooth && mb == SplineMode::Smooth) {
        // stays smooth: a point on the curve (the spans next to it are refitted)
    } else {
        entry["mode"] = "bezier";
        entry["tangentIn"] = vec_json(off(r0, s), twoD);
        entry["tangentOut"] = vec_json(off(r1, s), twoD);
        // The neighbours keep the handle of their far side (written down when their mode computed it) and take the new near one.
        const SplineHandles ha = spline_effective_handles(c, a), hb = spline_effective_handles(c, b);
        Json& ea = r[a];
        if (ma != SplineMode::Bezier) {
            ea["mode"] = "bezier";
            if (ha.hasIn) ea["tangentIn"] = vec_json(flat(ha.in, twoD), twoD);
        }
        ea["tangentOut"] = vec_json(off(q0, D3{sp.p0[0], sp.p0[1], sp.p0[2]}), twoD);
        Json& eb = r[b];
        if (mb != SplineMode::Bezier) {
            eb["mode"] = "bezier";
            if (hb.hasOut) eb["tangentOut"] = vec_json(flat(hb.out, twoD), twoD);
        }
        eb["tangentIn"] = vec_json(off(q2, D3{sp.p3[0], sp.p3[1], sp.p3[2]}), twoD);
    }
    const std::size_t at_i = a + 1;  // after the point before it (a closed curve's last span: at the end)
    r.insert(r.begin() + std::ptrdiff_t(at_i), entry);
    if (newIndex) *newIndex = int(at_i);
    return r;
}

Json spline_remove_point(const Json& points, std::size_t i) {
    Json r = points;
    if (!r.is_array() || i >= r.size() || r.size() <= kSplineToolMinPoints) return r;
    r.erase(r.begin() + std::ptrdiff_t(i));
    return r;
}

Json spline_append_point(const Json& points, Vec3 local, bool twoD) {
    Json r = points.is_array() ? points : Json::array();
    if (r.size() >= std::size_t(kSplineMaxPoints)) return r;
    Json entry = Json::object();
    entry["position"] = vec_json(local, twoD);
    r.push_back(entry);
    return r;
}

}  // namespace fa::editor
