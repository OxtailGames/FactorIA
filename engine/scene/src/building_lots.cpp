// Lots along a road (fa/scene/model_modifiers.h, building_lots): rectangles on the ground, on one or both sides of a spline, that a street of
// buildings is made from (the command building.street).
//
// Everything is double precision with + - * / and sqrt (and fa::det for the one angle), in a fixed order, so the same curve and parameters
// give the same bits. The lots are placed side by side in cells along the curve; each rectangle is straight, laid across the curve at the
// centre of its cell, so on a bend the rectangles of a side fan out on the outside and run into each other on the inside. A rectangle that
// would lie on the road or on a lot placed before it is left out instead of moved: the street keeps its regular rhythm.
#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/scene/model_modifiers.h"
#include "fa/scene/spline.h"

namespace fa {

namespace {

constexpr double kRoadTolerance =
    0.95;  // a corner nearer to the curve than this part of half the road's width is on the road
constexpr double kOverlapDepth =
    0.02;  // metres two lots may overlap before one is left out (the float noise of lots that touch)

struct LotRect {
    double cx = 0, cz = 0;
    double ax = 1, az = 0;  // unit axis along the lot's local +X
    double bx = 0, bz = 1;  // unit axis along the lot's local +Z
    double hw = 0, hd = 0;  // half width, half depth
    double radius = 0;      // from the centre to a corner
};

// The overlap depth of two rectangles along one axis (unit), negative when they are apart.
double axis_overlap(const LotRect& a, const LotRect& b, double ux, double uz) {
    const double ca = a.cx * ux + a.cz * uz, cb = b.cx * ux + b.cz * uz;
    const double ra = a.hw * std::fabs(a.ax * ux + a.az * uz) + a.hd * std::fabs(a.bx * ux + a.bz * uz);
    const double rb = b.hw * std::fabs(b.ax * ux + b.az * uz) + b.hd * std::fabs(b.bx * ux + b.bz * uz);
    return ra + rb - std::fabs(ca - cb);
}

// True when the two rectangles overlap by more than kOverlapDepth (separating axis test on the four edge normals).
bool rects_overlap(const LotRect& a, const LotRect& b) {
    const double dx = a.cx - b.cx, dz = a.cz - b.cz, reach = a.radius + b.radius;
    if (dx * dx + dz * dz > reach * reach) return false;
    return axis_overlap(a, b, a.ax, a.az) > kOverlapDepth && axis_overlap(a, b, a.bx, a.bz) > kOverlapDepth &&
           axis_overlap(a, b, b.ax, b.az) > kOverlapDepth && axis_overlap(a, b, b.bx, b.bz) > kOverlapDepth;
}

std::uint32_t lot_seed(std::uint32_t seed, int side, int index) {
    std::uint64_t z = (std::uint64_t(seed) << 32) ^ (std::uint64_t(side) << 24) ^ std::uint64_t(std::uint32_t(index));
    z += 0x9E3779B97F4A7C15ull;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    z ^= z >> 31;
    return std::uint32_t(z >> 32);
}

}  // namespace

Result<BuildingLots> building_lots(const SplineCurve& curve, const BuildingLotParams& p) {
    auto positive = [](float v) { return std::isfinite(v) && v > 0.0f && v <= 10000.0f; };
    if (!positive(p.lotWidth))
        return make_error(
            std::format("lotWidth {} is not a size: it must be a number of metres above 0 (at most 10000)", p.lotWidth),
            "Use the width of one lot along the road, for example 12.");
    if (!positive(p.lotDepth))
        return make_error(
            std::format("lotDepth {} is not a size: it must be a number of metres above 0 (at most 10000)", p.lotDepth),
            "Use how far a lot reaches away from the road, for example 16.");
    if (!std::isfinite(p.setback) || p.setback < 0.0f || p.setback > 10000.0f)
        return make_error(
            std::format("setback {} is not a distance: it must be 0 or more metres (at most 10000)", p.setback),
            "Use the strip kept free between the road's edge and the lots, for example 2.");
    if (!std::isfinite(p.gap) || p.gap < 0.0f || p.gap > 10000.0f)
        return make_error(std::format("gap {} is not a distance: it must be 0 or more metres (at most 10000)", p.gap),
                          "Use the space between two lots along the road, for example 1.");
    if (!std::isfinite(p.minLength) || p.minLength < 0.0f || p.minLength > 10000.0f)
        return make_error(
            std::format("minLength {} is not a length: it must be 0 or more metres (at most 10000)", p.minLength),
            "Use 0 to leave the end of the road empty, or the shortest lot you accept there.");
    if (curve.twoD)
        return make_error(
            "the spline is a 2D spline (space \"2D\"): lots stand on the ground of a 3D scene",
            "Use a spline with space \"3D\"; its points are (x, y, z) with y up and the lots lie in the x, z plane.");
    if (curve.pointCount < 2 || !(curve.length > 0.0))
        return make_error("the spline has no length (it needs two points that are apart)",
                          "Give the Spline at least two points with different positions.");

    const double w = p.lotWidth, d = p.lotDepth, gap = p.gap;
    const double cell = w + gap, length = curve.length;
    const double cells = std::floor(length / cell);
    const bool tail = !curve.closed && p.minLength > 0.0f && (length - cells * cell) - gap >= double(p.minLength) &&
                      (length - cells * cell) - gap > 1.0e-3;
    const int sides = p.side == BuildingLotSide::Both ? 2 : 1;
    const double perSide = cells + (tail ? 1.0 : 0.0);
    if (perSide * sides > double(kBuildingLotsMax))
        return make_error(
            std::format(
                "{} lots do not fit in one street: the most is {} (the spline is {:.1f} m long, a lot with its gap is "
                "{:.2f} m)",
                perSide * sides, kBuildingLotsMax, length, cell),
            "Raise lotWidth or gap, use one side, or put the street on a shorter spline.");

    BuildingLots out;
    std::vector<LotRect> placed;
    const BuildingLotSide order[2] = {p.side == BuildingLotSide::Right ? BuildingLotSide::Right : BuildingLotSide::Left,
                                      BuildingLotSide::Right};
    for (int s = 0; s < sides; ++s) {
        const BuildingLotSide side = order[s];
        const double sgn = side == BuildingLotSide::Right ? 1.0 : -1.0;
        const int count = int(perSide);
        for (int i = 0; i < count; ++i) {
            const bool isTail = i >= int(cells);
            const double start = double(i) * cell + gap * 0.5;
            const double width = isTail ? (length - double(i) * cell) - gap : w;
            const double mid = start + width * 0.5, end = start + width;
            const SplineSample sm = spline_sample(curve, mid);
            double tx = sm.tangent.x, tz = sm.tangent.z;
            const double tl = std::sqrt(tx * tx + tz * tz);
            if (tl < 1.0e-3) {
                ++out.skippedVertical;
                continue;
            }
            tx /= tl;
            tz /= tl;
            // The widest the road is under the lot, so a lot never starts inside a road that widens.
            const double roadW = std::max(
                {double(sm.width), double(spline_sample(curve, start).width), double(spline_sample(curve, end).width)});
            // Towards the lot: the right of the travel direction (x, z) = (-tz, tx) for the right side, the opposite for the left.
            const double nx = -tz * sgn, nz = tx * sgn;
            const double off = roadW * 0.5 + double(p.setback) + d * 0.5;
            LotRect r;
            r.cx = double(sm.position.x) + nx * off;
            r.cz = double(sm.position.z) + nz * off;
            // Local +Z points at the road (-n), local +X is (zz, -zx) for Mat4::rotate_y_deg.
            const double zx = -nx, zz = -nz;
            r.bx = zx;
            r.bz = zz;
            r.ax = zz;
            r.az = -zx;
            r.hw = width * 0.5;
            r.hd = d * 0.5;
            r.radius = std::sqrt(r.hw * r.hw + r.hd * r.hd);

            const double lx[4] = {-r.hw, r.hw, r.hw, -r.hw}, lz[4] = {-r.hd, -r.hd, r.hd, r.hd};
            double cx[4], cz[4];
            for (int k = 0; k < 4; ++k) {
                cx[k] = r.cx + r.ax * lx[k] + r.bx * lz[k];
                cz[k] = r.cz + r.az * lx[k] + r.bz * lz[k];
            }
            // The corners, the middle of each edge and the centre: a narrow road can cross an edge between its corners.
            // The distance is measured in the x, z plane (the road's height is its own).
            bool onRoad = false;
            for (int k = 0; k < 9 && !onRoad; ++k) {
                double px, pz;
                if (k < 4) {
                    px = cx[k];
                    pz = cz[k];
                } else if (k < 8) {
                    px = (cx[k - 4] + cx[(k - 3) % 4]) * 0.5;
                    pz = (cz[k - 4] + cz[(k - 3) % 4]) * 0.5;
                } else {
                    px = r.cx;
                    pz = r.cz;
                }
                SplineNearest nr = spline_nearest(curve, Vec3{float(px), sm.position.y, float(pz)});
                nr = spline_nearest(curve,
                                    Vec3{float(px), nr.position.y, float(pz)});  // at the height of the nearest point
                const double dx = double(nr.position.x) - px, dz = double(nr.position.z) - pz;
                const double half = double(spline_sample(curve, nr.distance).width) * 0.5 * kRoadTolerance;
                if (dx * dx + dz * dz < half * half) onRoad = true;
            }
            if (onRoad) {
                ++out.skippedRoad;
                continue;
            }
            bool overlaps = false;
            for (const LotRect& q : placed) {
                if (rects_overlap(r, q)) {
                    overlaps = true;
                    break;
                }
            }
            if (overlaps) {
                ++out.skippedOverlap;
                continue;
            }
            placed.push_back(r);

            BuildingLot lot;
            lot.position = Vec3{float(r.cx), sm.position.y, float(r.cz)};
            lot.yaw = float(det::atan2(float(zx), float(zz)) * 57.29577951308232);
            lot.width = float(width);
            lot.depth = float(d);
            for (int k = 0; k < 4; ++k) lot.corners[k] = Vec2{float(cx[k]), float(cz[k])};
            lot.side = side;
            lot.index = i;
            lot.distance = float(mid);
            lot.seed = lot_seed(p.seed, side == BuildingLotSide::Right ? 1 : 0, i);
            out.lots.push_back(lot);
        }
    }
    return out;
}

}  // namespace fa
