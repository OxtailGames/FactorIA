// The `cliff` operation of a model document: see fa/scene/model_cliff.h.
#include "fa/scene/model_cliff.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/scene/model_strata.h"

namespace fa {

namespace {

constexpr double kSize = 1.0e4;

ModelFieldInfo mk(std::string key, std::string type, std::string doc, std::optional<Json> def, std::optional<double> mn,
                  std::optional<double> mx) {
    ModelFieldInfo f;
    f.key = std::move(key);
    f.type = std::move(type);
    f.doc = std::move(doc);
    f.def = std::move(def);
    f.min = mn;
    f.max = mx;
    return f;
}
// The shortest text that reads back as the same float ("0.3", not 0.30000001192092896).
double clean(float v) { return std::stod(std::format("{}", v)); }
ModelFieldInfo num(std::string key, std::string doc, float def, double mn, double mx) {
    return mk(std::move(key), "number", std::move(doc), Json(clean(def)), mn, mx);
}
float flt(const Json& p, const char* key, float def) {
    return p.contains(key) && p[key].is_number() ? p[key].get<float>() : def;
}
std::string metres(double v) { return std::format("{:.4g}", v); }

// The sdf of the wall: one box per segment, joined with a smooth union. Interior ends reach half a thickness past the point so the
// corners overlap; the two free ends stop at their points.
ModelSdf build_sdf(const ModelCliffOp& op, std::uint32_t group, std::optional<Vec4> color) {
    ModelSdf sdf;
    std::vector<int> roots;
    const std::size_t segments = op.points.size() < 2 ? 0 : op.points.size() - 1;
    for (std::size_t k = 0; k < segments; ++k) {
        const Vec3 a = op.points[k], b = op.points[k + 1];
        const float dx = b.x - a.x, dz = b.z - a.z, dy = b.y - a.y;
        const float flat = std::sqrt(dx * dx + dz * dz);
        const float length = std::sqrt(flat * flat + dy * dy);
        if (length < 1e-4f) continue;
        const float yaw = flat > 1e-6f ? det::atan2(-dz, dx) * 57.29578f : 0.0f;
        const float roll = det::atan2(dy, std::max(flat, 1e-6f)) * 57.29578f;
        // A ring (first point == last) pads its two free ends too, so the corner where it closes has no notch.
        const bool ring = segments > 1 && length_sq(op.points.front() - op.points.back()) < 1e-6f;
        const float startPad = k == 0 && !ring ? 0.0f : 0.5f * op.depth,
                    endPad = k + 1 == segments && !ring ? 0.0f : 0.5f * op.depth;
        const float full = length + startPad + endPad;
        // The box is centred on its middle; the middle sits (endPad - startPad) / 2 along the segment from its own middle.
        const float shift = 0.5f * (endPad - startPad);
        const Vec3 along = {dx / length, dy / length, dz / length};
        const Vec3 mid = {0.5f * (a.x + b.x) + along.x * shift, 0.5f * (a.y + b.y) + along.y * shift,
                          0.5f * (a.z + b.z) + along.z * shift};
        const float total = op.height + op.sink;
        // Up in the segment's own frame (rolled by the slope): the wall leans with the ground, so its height is measured across it.
        const Mat4 frame = Mat4::trs({0, 0, 0}, {0, yaw, roll}, {1, 1, 1});
        const Vec3 up = frame.transform_dir({0, 1, 0});
        const float lift = 0.5f * (op.height - op.sink);
        ModelSdfShapeParams shape;
        shape.shape = ModelSdfShape::Box;
        shape.size = {full, total, op.depth};
        shape.round = op.round;
        const Mat4 local =
            Mat4::trs({mid.x + up.x * lift, mid.y + up.y * lift, mid.z + up.z * lift}, {0, yaw, roll}, {1, 1, 1});
        roots.push_back(sdf.add_shape(shape, local, ModelSdfBlend::Union, op.smooth, group, color));
    }
    if (!roots.empty())
        sdf.set_root(roots.size() == 1 ? roots[0]
                                       : sdf.add_group(roots, Mat4::identity(), ModelSdfBlend::Union, 0, -1));
    return sdf;
}

ModelSdfMeshParams mesh_params(const ModelCliffOp& op) {
    ModelSdfMeshParams q;
    q.voxelSize = op.voxelSize;
    q.noiseAmplitude = op.noiseAmplitude;
    q.noiseFrequency = op.noiseFrequency;
    q.noiseOctaves = op.noiseOctaves;
    q.noiseSeed = op.noiseSeed;
    q.strata = op.strata;
    q.strataAxis = op.strataAxis;
    q.strataDepth = op.strataDepth;
    // The layers count from the lowest point along the axis, whatever the altitude of the wall.
    float low = 1e30f;
    for (const Vec3& p : op.points) low = std::min(low, op.strataAxis == 0 ? p.x : op.strataAxis == 2 ? p.z : p.y);
    if (!op.points.empty())
        for (ModelSdfStratum& s : q.strata) s.height += low;
    q.targetTriangles = op.targetTriangles;
    if (op.hasMaxError) q.maxError = op.maxError;
    return q;
}

}  // namespace

ModelOpInfo model_cliff_op_info() {
    std::vector<ModelFieldInfo> f;
    ModelFieldInfo points =
        mk("points", "points3",
           "The foot of the wall: [x, y, z] points in metres, at least 2 and no two in a row in the same "
           "place. The wall runs through them in straight pieces; its base follows their heights.",
           std::nullopt, -kSize, kSize);
    points.required = true;
    points.minItems = 2;
    points.maxItems = int(kModelCliffMaxPoints);
    f.push_back(points);
    f.push_back(num("height", "How far the wall rises above the points, metres.", 6, 0.1, 500));
    f.push_back(num("depth", "Thickness of the wall, metres, centred on the line of the points.", 2, 0.1, 200));
    f.push_back(num("sink", "How far the wall goes below the points, metres, so its foot is buried in uneven ground.",
                    0.5f, 0, 100));
    f.push_back(
        num("round", "Radius of the rounded edges of each piece, metres (at most half the depth).", 0.3f, 0, 50));
    f.push_back(num("smooth",
                    "Metres over which two pieces melt into each other at a bend of the line (0: a hard crease).", 0.5f,
                    0, 50));
    f.push_back(num("voxelSize",
                    "Size of a sampling cell, metres: smaller is more detailed and slower. A wall that would need more "
                    "than 12 million samples is a problem that names the voxel size that fits.",
                    0.25f, 0.01, 20));
    f.push_back(mk("targetTriangles", "integer",
                   "Decimate down to about this many triangles. Left out: only `maxError` limits the decimation.",
                   std::nullopt, 8, 1000000));
    f.push_back(
        mk("maxError", "number",
           "Largest error decimation may introduce, metres. 0: no decimation. Left out: a quarter of a cell when "
           "there is no `targetTriangles`.",
           std::nullopt, 0, 1));
    f.push_back(num("noiseAmplitude",
                    "Roughness: seeded noise of about this size in metres moves the rock face. 0: smooth.", 0.3f, 0,
                    10));
    f.push_back(num("noiseFrequency", "Noise features per metre.", 0.8f, 0.001, 1000));
    f.push_back(mk("noiseOctaves", "integer", "Layers of noise: each doubles the frequency and halves the amplitude.",
                   Json(3), 1, 6));
    f.push_back(
        mk("noiseSeed", "integer", "Chooses the noise pattern; change it for another cliff.", Json(0), 0, 2000000000));
    ModelFieldInfo strata = mk(
        "strata", "strata",
        "Layers of rock, from the bottom up, as in `sdf`: a list of {\"height\": top of the layer in metres above the "
        "lowest point of `points` (each higher than the last; the last goes on upwards), \"color\": vertex colour "
        "(default white), \"hardness\": 0 to 1 (default 0.5), \"erosion\": 0 to 1 (default 0.5)}. A soft layer is worn "
        "back by erosion * (1 - hardness) * `strataDepth`, so the harder layer above it overhangs as a ledge. 1 to 16 "
        "layers. Left out: no strata.",
        std::nullopt, std::nullopt, std::nullopt);
    strata.minItems = 1;
    strata.maxItems = int(kModelStrataMax);
    f.push_back(strata);
    ModelFieldInfo axis =
        mk("strataAxis", "choice",
           "The axis the layers are stacked along: \"y\" (default, horizontal layers), \"x\" or \"z\".", Json("y"),
           std::nullopt, std::nullopt);
    axis.choices = {"x", "y", "z"};
    f.push_back(axis);
    f.push_back(num("strataDepth",
                    "How far a fully soft layer (hardness 0, erosion 1) is worn back, metres. Only with `strata`.",
                    0.08f, 0, 5));
    return {"cliff", "primitive",
            "A wall of rock along a line of points: `height` above them, `depth` thick, one signed-distance piece per "
            "segment joined smoothly and meshed like an `sdf` (a closed manifold surface), so `strata` and the noise "
            "fields work as they do there. For the edge of a plateau, a quarry face or the side of a canyon; "
            "`rock.cliff` writes one along a Spline of the scene or the edge of a terrain at a height. It is a "
            "primitive: `align` places it.",
            std::move(f)};
}

ModelCliffOp model_cliff_op_read(const Json& p) {
    ModelCliffOp op;
    if (p.contains("points") && p["points"].is_array())
        for (const Json& v : p["points"])
            if (v.is_array() && v.size() == 3)
                op.points.push_back({v[0].get<float>(), v[1].get<float>(), v[2].get<float>()});
    op.height = flt(p, "height", op.height);
    op.depth = flt(p, "depth", op.depth);
    op.sink = flt(p, "sink", op.sink);
    op.round = flt(p, "round", op.round);
    op.smooth = flt(p, "smooth", op.smooth);
    op.voxelSize = flt(p, "voxelSize", op.voxelSize);
    if (p.contains("targetTriangles") && p["targetTriangles"].is_number())
        op.targetTriangles = static_cast<std::size_t>(p["targetTriangles"].get<double>());
    if (p.contains("maxError") && p["maxError"].is_number()) {
        op.maxError = p["maxError"].get<float>();
        op.hasMaxError = true;
    }
    op.noiseAmplitude = flt(p, "noiseAmplitude", op.noiseAmplitude);
    op.noiseFrequency = flt(p, "noiseFrequency", op.noiseFrequency);
    if (p.contains("noiseOctaves") && p["noiseOctaves"].is_number()) op.noiseOctaves = p["noiseOctaves"].get<int>();
    if (p.contains("noiseSeed") && p["noiseSeed"].is_number()) op.noiseSeed = p["noiseSeed"].get<int>();
    if (p.contains("strata")) op.strata = model_strata_parse(p["strata"]);
    if (p.contains("strataAxis") && p["strataAxis"].is_string()) {
        const std::string a = p["strataAxis"].get<std::string>();
        op.strataAxis = a == "x" ? 0 : a == "z" ? 2 : 1;
    }
    op.strataDepth = flt(p, "strataDepth", op.strataDepth);
    return op;
}

std::vector<ModelIssue> model_cliff_problems(const ModelCliffOp& op) {
    std::vector<ModelIssue> out;
    for (std::size_t k = 1; k < op.points.size(); ++k) {
        const Vec3 d = op.points[k] - op.points[k - 1];
        if (d.x * d.x + d.y * d.y + d.z * d.z < 1e-6f)
            out.push_back(
                {"/points/" + std::to_string(k),
                 std::format("points {} and {} are in the same place, so the wall has no direction there", k - 1, k),
                 "Remove one of them, or move it at least a centimetre."});
    }
    if (op.round > 0.5f * op.depth + 1e-6f)
        out.push_back({"/round",
                       std::format("round {} is more than half the depth ({}): the edges would meet inside the wall",
                                   op.round, op.depth),
                       "Lower `round` to at most " + metres(0.5 * op.depth) + ", or raise `depth`."});
    if (op.round > 0.5f * (op.height + op.sink) + 1e-6f)
        out.push_back(
            {"/round",
             std::format("round {} is more than half the height with the sink ({})", op.round, op.height + op.sink),
             "Lower `round`, or raise `height`."});
    if (!out.empty() || op.points.size() < 2) return out;
    // The sampling grid the mesher would use (the same arithmetic as model_sdf_mesh), so the limit is reported here with a pointer.
    const ModelSdf sdf = build_sdf(op, 0, std::nullopt);
    Vec3 lo{}, hi{};
    if (sdf.empty() || !sdf.bounds(lo, hi)) return out;
    const float margin = std::fabs(op.noiseAmplitude), h = std::max(op.voxelSize, 1.0e-4f), pad = 2.0f * h;
    const Vec3 ext = hi - lo + Vec3{2 * (margin + pad), 2 * (margin + pad), 2 * (margin + pad)};
    const double gx = std::ceil(double(ext.x) / h) + 1, gy = std::ceil(double(ext.y) / h) + 1,
                 gz = std::ceil(double(ext.z) / h) + 1;
    const double samples = gx * gy * gz, cost = samples * double(sdf.leaf_count());
    if (samples > double(kModelSdfMaxSamples) || cost > double(kModelSdfMaxCost)) {
        const double needed = double(h) *
                              std::max(det::f64::cbrt(samples / double(kModelSdfMaxSamples)),
                                       det::f64::cbrt(cost / double(kModelSdfMaxCost))) *
                              1.02;
        out.push_back(
            {"/voxelSize",
             std::format("the wall would sample {:.0f} points ({} m cells over {} x {} x {} m, {} piece(s)), more "
                         "than the {} points or {} evaluations the mesher allows",
                         samples, metres(h), metres(ext.x), metres(ext.y), metres(ext.z), sdf.leaf_count(),
                         kModelSdfMaxSamples, kModelSdfMaxCost),
             "Raise `voxelSize` to " + metres(needed) + " or more, or make the wall in several `cliff` nodes."});
    }
    return out;
}

Result<ModelMesh> model_cliff_mesh(const ModelCliffOp& op, std::uint32_t group, std::optional<Vec4> color,
                                   ModelSdfMeshInfo* info) {
    ModelSdf sdf = build_sdf(op, group, color);
    if (sdf.empty())
        return make_error("the cliff has no segment of length", "Give `points` at least two different places.");
    return model_sdf_mesh(sdf, mesh_params(op), info);
}

}  // namespace fa
