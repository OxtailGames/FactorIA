// Road junctions (spline_junction.h). No std::sin/cos here (the determinism scan): angles go through fa::det.
#include "fa/scene/spline_junction.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <numeric>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/model_kernel.h"

namespace fa {

namespace {

constexpr double kJPi = 3.14159265358979323846;
constexpr double kTwoPi = 2.0 * kJPi;

bool finite3(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

struct Arm {
    Vec3 pos{};
    Vec3 dir{};   // unit, in the plane, away from the centre
    Vec3 side{};  // cross(up, dir): the counter-clockwise side seen from above
    double half = 2.0;
    double scale = 1.0;  // junction metres per curve metre
    double angle = 0.0;
    double need = 0.0;
};

struct Corner {
    bool round = false;
    double sa = 0.0, sb = 0.0;  // distance of the sharp corner from the centre along the arms a and b
    double k = 0.0;             // distance from the sharp corner to the tangent points
    double phi = 0.0;
};

Vec3 unit_or(Vec3 v, Vec3 fallback) {
    const float l = length(v);
    return (l > 1e-9f && std::isfinite(l)) ? v * (1.0f / l) : fallback;
}

}  // namespace

Result<SplineJunctionResult> spline_junction(const std::vector<SplineJunctionArm>& in, const SplineJunctionOptions& o) {
    const std::size_t n = in.size();
    if (n < 2 || n > std::size_t(kSplineJunctionMaxArms))
        return make_error(std::format("a junction joins 2 to {} roads, got {}", kSplineJunctionMaxArms, n),
                          n < 2 ? "Name at least two splines (and the end of each that meets the junction)."
                                : "Split the crossing into two junctions joined by a short road.");
    if (!(o.cornerRadius >= 0.0f) || !std::isfinite(o.cornerRadius) || o.cornerRadius > 1000.0f)
        return make_error(std::format("cornerRadius {} is not between 0 and 1000 metres", o.cornerRadius),
                          "Use 0 for sharp corners or a radius such as 2.");
    if (o.cornerSegments < 1 || o.cornerSegments > 32)
        return make_error(std::format("cornerSegments {} is not between 1 and 32", o.cornerSegments),
                          "Use 6 for a smooth corner.");
    if (!(o.minTrim >= 0.0f) || !std::isfinite(o.minTrim) || !(o.maxGap >= 0.0f) || !std::isfinite(o.maxGap))
        return make_error("minTrim and maxGap must be 0 or more", "Defaults: minTrim 0.25, maxGap 0.5.");

    // ---- the ends of the roads
    std::vector<Arm> arms(n);
    Vec3 up{0, 0, 0};
    Vec3 centre{0, 0, 0};
    for (std::size_t i = 0; i < n; ++i) {
        const SplineJunctionArm& a = in[i];
        if (!a.curve || a.curve->pointCount < 2 || !(a.curve->length > 1e-6))
            return make_error(std::format("arm {} has a spline with no length", i),
                              "Every road of a junction needs at least 2 points that are not in the same place.");
        if (!(a.halfWidth > 0.0f) || !std::isfinite(a.halfWidth))
            return make_error(std::format("arm {} has a width of {} m", i, a.halfWidth * 2.0f),
                              "Give a road a width above 0.");
        const SplineSample s = spline_sample(*a.curve, a.atEnd ? a.curve->length : 0.0);
        Vec3 t = a.toJunction.transform_dir(s.tangent);
        const Vec3 u = a.toJunction.transform_dir(s.up);
        arms[i].pos = a.toJunction.transform_point(s.position);
        arms[i].scale = double(length(t));
        arms[i].half = double(a.halfWidth) * double(length(a.toJunction.transform_dir(s.right)));
        if (!finite3(arms[i].pos) || !finite3(t) || !finite3(u) || !(arms[i].scale > 1e-9))
            return make_error(std::format("arm {} has a NaN or a zero scale in its transform", i),
                              "Check the Transform of the spline's entity.");
        arms[i].dir = a.atEnd ? t * -1.0f : t;
        up = up + unit_or(u, {0, 1, 0});
        centre = centre + arms[i].pos;
    }
    centre = centre * (1.0f / float(n));
    up = unit_or(up, {0, 1, 0});
    for (std::size_t i = 0; i < n; ++i) {
        const float gap = length(arms[i].pos - centre);
        if (gap > o.maxGap)
            return make_error(
                std::format("the {} of arm {} is {:.2f} m from the centre of the junction, more than {} m",
                            in[i].atEnd ? "end" : "start", i, gap, o.maxGap),
                "Put the road ends at one point first: spline.connect snaps the ends of the named splines together and "
                "adds the junction.");
        Vec3 d = arms[i].dir - up * dot(arms[i].dir, up);
        if (!(length(d) > 1e-6f))
            return make_error(std::format("arm {} leaves the junction straight up or down", i),
                              "A junction is a flat surface: the roads must leave it sideways.");
        arms[i].dir = unit_or(d, {1, 0, 0});
        arms[i].side = cross(up, arms[i].dir);
    }

    // ---- order by angle around the centre
    const Vec3 e1 = arms[0].dir;
    const Vec3 e2 = cross(up, e1);
    for (Arm& a : arms) {
        double ang = double(det::atan2(dot(a.dir, e2), dot(a.dir, e1)));
        if (ang < 0.0) ang += kTwoPi;
        a.angle = ang;
    }
    std::vector<std::size_t> ord(n);
    std::iota(ord.begin(), ord.end(), std::size_t{0});
    std::stable_sort(ord.begin(), ord.end(),
                     [&](std::size_t x, std::size_t y) { return arms[x].angle < arms[y].angle; });

    // ---- the corners and how far every road is cut back
    std::vector<Corner> corners(n);
    for (std::size_t k = 0; k < n; ++k) {
        const std::size_t ia = ord[k], ib = ord[(k + 1) % n];
        double phi = arms[ib].angle - arms[ia].angle;
        if (k + 1 == n) phi += kTwoPi;  // the way round from the last arm to the first
        if (phi < 0.0175)
            return make_error(
                std::format("arms {} and {} leave the junction in nearly the same direction (less than 1 degree apart)",
                            ia, ib),
                "Two roads cannot share a direction: move one of the splines, or use one road and a lane marking.");
        Corner& c = corners[k];
        c.phi = phi;
        if (phi >= kJPi - 1e-3) continue;  // a straight edge joins the two mouths
        float sh, ch, sf, cf;
        det::sin_cos(float(phi * 0.5), sh, ch);
        det::sin_cos(float(phi), sf, cf);
        const double ha = arms[ia].half, hb = arms[ib].half;
        c.round = true;
        c.sa = (hb + ha * double(cf)) / double(sf);
        c.sb = (ha + hb * double(cf)) / double(sf);
        c.k = o.cornerRadius > 0.0f ? double(o.cornerRadius) * double(ch) / double(sh) : 0.0;
        arms[ia].need = std::max(arms[ia].need, c.sa + c.k);
        arms[ib].need = std::max(arms[ib].need, c.sb + c.k);
    }

    SplineJunctionResult out;
    out.center = centre;
    out.up = up;
    out.arms.resize(n);
    for (std::size_t i = 0; i < n; ++i) {
        const SplineCurve& cv = *in[i].curve;
        const double trimJ = std::max(arms[i].need, double(o.minTrim));
        const double trim = trimJ / arms[i].scale;
        if (!(trim < cv.length - 1e-3))
            return make_error(std::format("arm {} is {:.2f} m long but the junction needs {:.2f} m of it (half the "
                                          "width, plus the corner radius)",
                                          i, cv.length, trim),
                              "Make the road longer, narrower, or lower cornerRadius.");
        SplineJunctionArmResult& r = out.arms[i];
        r.trim = trim;
        r.distance = in[i].atEnd ? cv.length - trim : trim;
        const SplineSample m = spline_sample(cv, r.distance);
        const Vec3 mid = in[i].toJunction.transform_point(m.position);
        Vec3 side = in[i].toJunction.transform_dir(m.right * in[i].halfWidth);
        if (dot(side, arms[i].side) < 0.0f) side = side * -1.0f;
        r.mouthA = mid + side;
        r.mouthB = mid - side;
    }

    // ---- the outline, counter-clockwise seen from above
    std::vector<Vec3> ring;
    auto at = [&](std::size_t i, double s, double lateral) {
        return centre + arms[i].dir * float(s) + arms[i].side * float(lateral);
    };
    for (std::size_t k = 0; k < n; ++k) {
        const std::size_t ia = ord[k], ib = ord[(k + 1) % n];
        ring.push_back(out.arms[ia].mouthB);
        ring.push_back(out.arms[ia].mouthA);
        const Corner& c = corners[k];
        if (!c.round) continue;
        const Vec3 ta = at(ia, c.sa + c.k, arms[ia].half);
        const Vec3 tb = at(ib, c.sb + c.k, -arms[ib].half);
        if (c.k < 1e-6) {
            ring.push_back(ta);
            continue;
        }
        // The arc is centred in the pocket between the roads, outside the surface, and turns clockwise seen from above from ta to tb.
        const Vec3 centreArc = ta + arms[ia].side * o.cornerRadius;
        const Vec3 u0 = (ta - centreArc) * (1.0f / o.cornerRadius);
        const Vec3 u1 = cross(up, u0);
        const double sweep = kJPi - c.phi;
        ring.push_back(ta);
        for (int j = 1; j < o.cornerSegments; ++j) {
            float sn, cs;
            det::sin_cos(float(sweep * double(j) / double(o.cornerSegments)), sn, cs);
            ring.push_back(centreArc + (u0 * cs - u1 * sn) * o.cornerRadius);
        }
        ring.push_back(tb);
    }

    // coincident neighbours go (the mouth and the start of a corner often are one point)
    std::vector<Vec3> poly;
    for (const Vec3& p : ring)
        if (poly.empty() || length(p - poly.back()) > 1e-5f) poly.push_back(p);
    while (poly.size() > 1 && length(poly.front() - poly.back()) <= 1e-5f) poly.pop_back();
    if (poly.size() < 3) return make_error("the junction has no surface", "Raise minTrim or widen the roads.");

    std::vector<Vec2> flat;
    flat.reserve(poly.size());
    for (const Vec3& p : poly) flat.push_back({dot(p - centre, e1), dot(p - centre, e2)});
    double area = 0.0;
    for (std::size_t i = 0; i < flat.size(); ++i) {
        const Vec2 a = flat[i], b = flat[(i + 1) % flat.size()];
        area += double(a.x) * double(b.y) - double(b.x) * double(a.y);
    }
    if (area < 0.0) {
        std::reverse(poly.begin(), poly.end());
        std::reverse(flat.begin(), flat.end());
    }
    const std::vector<std::uint32_t> tri = triangulate_polygon(flat, {});
    if (tri.size() < 3)
        return make_error("the outline of the junction could not be filled",
                          "Lower cornerRadius or move the roads apart.");

    MeshInput mi;
    for (std::size_t i = 0; i < poly.size(); ++i) {
        mi.positions.insert(mi.positions.end(), {poly[i].x, poly[i].y, poly[i].z});
        mi.normals.insert(mi.normals.end(), {up.x, up.y, up.z});
        mi.uvs.insert(mi.uvs.end(), {flat[i].y * o.uScale, flat[i].x * o.vScale});
        mi.tangents.insert(mi.tangents.end(), {e1.x, e1.y, e1.z, 1.0f});
    }
    mi.indices = tri;
    mi.hasIndices = true;
    auto mesh = build_mesh_data(mi);
    if (!mesh.ok()) return mesh.error();
    out.mesh = std::move(mesh.value());
    return out;
}

// ---- the component -------------------------------------------------------------------------------------------------------------------

namespace {

void problem(std::vector<WorldProblem>& out, std::string pointer, std::string message, std::string hint) {
    out.push_back({true, std::move(pointer), std::move(message), std::move(hint)});
}

}  // namespace

std::vector<WorldProblem> spline_junction_problems(const SplineJunction& j) {
    std::vector<WorldProblem> out;
    if (!j.arms.is_array()) {
        problem(out, "/arms", "SplineJunction.arms must be a list of {\"spline\", \"end\"} objects",
                "Example: [{\"spline\": \"roadA\", \"end\": \"end\"}, {\"spline\": \"roadB\", \"end\": \"start\"}].");
        return out;
    }
    if (j.arms.size() < 2 || j.arms.size() > std::size_t(kSplineJunctionMaxArms))
        problem(out, "/arms",
                std::format("SplineJunction.arms has {} entries, a junction joins 2 to {} roads", j.arms.size(),
                            kSplineJunctionMaxArms),
                j.arms.size() < 2 ? "Name at least two splines (spline.connect does it for you)."
                                  : "Split the crossing into two junctions joined by a short road.");
    const std::vector<std::string> ends = {"start", "end"};
    std::vector<std::string> seen;
    for (std::size_t i = 0; i < j.arms.size(); ++i) {
        const Json& a = j.arms[i];
        const std::string at = "/arms/" + std::to_string(i);
        if (!a.is_object()) {
            problem(out, at, "SplineJunction.arms[" + std::to_string(i) + "] is not an object",
                    "Use {\"spline\": \"roadA\", \"end\": \"end\"}.");
            continue;
        }
        if (!a.contains("spline") || !a["spline"].is_string() || a["spline"].get<std::string>().empty()) {
            problem(out, at + "/spline", "an arm needs the id or name of its spline, as a string",
                    "Example: \"spline\": \"roadA\".");
            continue;
        }
        const std::string end = a.contains("end") && a["end"].is_string() ? a["end"].get<std::string>() : std::string();
        if (end != "start" && end != "end")
            problem(out, at + "/end",
                    std::format("the end of an arm is \"start\" or \"end\", got {}",
                                a.contains("end") ? a["end"].dump() : std::string("nothing")),
                    "Which end of the spline meets the junction. " +
                        (end.empty() ? std::string() : did_you_mean(end, ends)));
        if (a.contains("width") &&
            (!a["width"].is_number() || !(a["width"].get<double>() >= 0.0) || a["width"].get<double>() > 10000.0))
            problem(out, at + "/width", "width is a number of metres from 0 to 10000",
                    "0 (or no width) takes the width of the road.");
        const std::string key = a["spline"].get<std::string>() + "/" + end;
        if (std::find(seen.begin(), seen.end(), key) != seen.end())
            problem(out, at, "the " + end + " of '" + a["spline"].get<std::string>() + "' is named twice",
                    "Every road end meets a junction once.");
        seen.push_back(key);
    }
    return out;
}

SplineJunctionOptions spline_junction_options(const SplineJunction& j) {
    SplineJunctionOptions o;
    o.cornerRadius = j.cornerRadius;
    o.cornerSegments = j.cornerSegments;
    o.minTrim = j.minTrim;
    o.maxGap = j.maxGap;
    o.uScale = j.uScale;
    o.vScale = j.vScale;
    return o;
}

void register_spline_junction_components(TypeRegistry& r) {
    r.add<SplineJunction>(
         "SplineJunction",
         "Where 2 to 6 roads (Splines with a SplineMesh) meet: a filled surface with rounded corners that joins the "
         "road edges, and the roads "
         "stop short of it so the meshes meet edge to edge, without a gap or an overlap. The entity of this component "
         "is the junction (its "
         "position is where the roads meet); `arms` names each spline and the end that meets here. The engine builds "
         "the surface as a "
         "child (never saved, not in the Hierarchy) and builds it again, and cuts the roads again, whenever the "
         "junction, one of the splines "
         "or one of their SplineMesh is edited. The command spline.connect snaps the ends of named splines to one "
         "point and adds this "
         "component in one call. The roads' ends must be within `maxGap` of one another. Every SplineMesh on a named "
         "spline is cut, a kerb "
         "along the same spline too. Deterministic (docs/modeling/MODELING_SPLINES.md, \"Junctions\").",
         "Scene")
        .field("enabled", &SplineJunction::enabled, "false: no surface, and the roads run to their ends again.")
        .field(
            "arms", &SplineJunction::arms,
            "The roads: a list of 2 to 6 objects {\"spline\": \"<entity id or name>\", \"end\": \"start\" | \"end\", "
            "\"width\": metres}. "
            "`end` is the end of the spline that meets the junction. `width` is optional: the width of the road's "
            "surface there (0 or "
            "missing = from the SplineMesh of that spline: its profile times the spline's width; a spline with no "
            "SplineMesh uses its own "
            "width). Example: [{\"spline\": \"north\", \"end\": \"end\"}, {\"spline\": \"east\", \"end\": \"start\"}].")
        .elements("object")
        .field("cornerRadius", &SplineJunction::cornerRadius,
               "Radius in metres of the rounded corners between two neighbouring roads. 0 = sharp corners. Default 2. "
               "The bigger it is, the "
               "farther back the roads are cut (half the road's width plus the radius, for roads at 90 degrees).")
        .range(0, 1000)
        .field("cornerSegments", &SplineJunction::cornerSegments, "Lines of every rounded corner, 1 to 32. Default 6.")
        .range(1, 32)
        .field("minTrim", &SplineJunction::minTrim,
               "The least a road is cut back, metres. Default 0.25: two straight roads still leave a little surface "
               "between them.")
        .range(0, 1000)
        .field("maxGap", &SplineJunction::maxGap,
               "The farthest a road's end may be from the centre of the junction, metres. Default 0.5. Farther is an "
               "error that tells you to "
               "run spline.connect.")
        .range(0, 1000)
        .asset_field(
            "material", &SplineJunction::material, "material",
            "Project-relative *.material.json of the surface. \"\" (default) = the one of the first road's SplineMesh.")
        .asset_field("texture", &SplineJunction::texture, "texture",
                     "Base colour texture. \"\" (default) = the one of the first road's SplineMesh.")
        .field("color", &SplineJunction::color, "Base colour, multiplied with the texture. Default white.")
        .field("uScale", &SplineJunction::uScale, "Texture repeats per metre across the first road (u).")
        .field("vScale", &SplineJunction::vScale, "Texture repeats per metre along the first road (v).")
        .field("castShadows", &SplineJunction::castShadows, "false: the surface casts no shadow. Default true.")
        .field("collider", &SplineJunction::collider,
               "true: a static mesh collider over the surface (the roads have their own colliders, from their "
               "SplineMesh). Default false.")
        .field("inGroundTexture", &SplineJunction::inGroundTexture,
               "true: the surface is composed into the ground texture of the terrain under it, as a SplineMesh with "
               "inGroundTexture (set it on the roads too). Default false.");
}

}  // namespace fa
