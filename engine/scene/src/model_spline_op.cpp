// The `spline` operation of a model document: see fa/scene/model_spline_op.h.
#include "fa/scene/model_spline_op.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <initializer_list>

#include "fa/core/strings.h"

namespace fa {

namespace {

const double kInf = 1.0e7;

ModelFieldInfo mk(std::string key, std::string type, std::string doc, std::optional<Json> def = std::nullopt,
                  std::optional<double> mn = std::nullopt, std::optional<double> mx = std::nullopt) {
    ModelFieldInfo f;
    f.key = std::move(key);
    f.type = std::move(type);
    f.doc = std::move(doc);
    f.def = std::move(def);
    f.min = mn;
    f.max = mx;
    return f;
}
// The shortest text that reads back as the same float, as a double ("0.02", not 0.019999999552965164).
double clean(float v) { return std::stod(std::format("{}", v)); }
ModelFieldInfo num(std::string key, std::string doc, float def, double mn, double mx) {
    return mk(std::move(key), "number", std::move(doc), Json(clean(def)), mn, mx);
}
ModelFieldInfo whole(std::string key, std::string doc, int def, int mn, int mx) {
    return mk(std::move(key), "integer", std::move(doc), Json(def), mn, mx);
}
ModelFieldInfo flag(std::string key, std::string doc, bool def) {
    return mk(std::move(key), "boolean", std::move(doc), Json(def));
}
ModelFieldInfo pick_field(std::string key, std::string doc, std::vector<std::string> choices, const std::string& def) {
    ModelFieldInfo f = mk(std::move(key), "choice", std::move(doc), Json(def));
    f.choices = std::move(choices);
    return f;
}

template <class E>
E pick(const Json& p, const char* key, std::initializer_list<const char*> names) {
    if (!p.contains(key) || !p[key].is_string()) return E(0);
    const std::string s = p[key].get<std::string>();
    int i = 0;
    for (const char* n : names) {
        if (s == n) return E(i);
        ++i;
    }
    return E(0);
}
float flt(const Json& p, const char* key, float def) {
    return p.contains(key) && p[key].is_number() ? p[key].get<float>() : def;
}
int inte(const Json& p, const char* key, int def) {
    if (!p.contains(key) || !p[key].is_number()) return def;
    const double v = p[key].get<double>();
    return int(std::clamp(v, -2147483648.0, 2147483647.0));
}
bool boo(const Json& p, const char* key, bool def) {
    return p.contains(key) && p[key].is_boolean() ? p[key].get<bool>() : def;
}

const std::vector<std::string>& field_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> out;
        for (const ModelFieldInfo& f : model_spline_op_info().fields) out.push_back(f.key);
        return out;
    }();
    return names;
}

}  // namespace

ModelOpInfo model_spline_op_info() {
    const Spline sp;
    const SplineMesh d;
    std::vector<ModelFieldInfo> f;
    ModelFieldInfo points = mk("points", "splinepoints",
                               "The points of the curve, as in the `Spline` component: a list of {\"position\": [x, y, "
                               "z], \"mode\": \"smooth\" | "
                               "\"bezier\" | \"corner\", \"roll\": degrees, \"width\": metres, \"tangentIn\": [x, y, "
                               "z], \"tangentOut\": [x, y, z]}; only "
                               "`position` is required. At least 2, at most 1024. In the model's space (metres).");
    points.required = true;
    points.minItems = 2;
    points.maxItems = kSplineMaxPoints;
    f.push_back(points);
    f.push_back(flag("closed", "The last point joins the first (a ring). Needs 3 or more points.", sp.closed));
    f.push_back(pick_field("space", "\"3d\", or \"2d\" to drop the z of every point (the curve stays in the XY plane).",
                           {"3d", "2d"}, "3d"));
    f.push_back(num("width", "Metres: the width of a point that has none of its own.", sp.width, 0, kSplineMaxWidth));
    f.push_back(mk("up", "vec3", "The reference up of the frames of the curve (3D only). Default [0, 1, 0].",
                   Json::array({clean(sp.up.x), clean(sp.up.y), clean(sp.up.z)}), -1.0e6, 1.0e6));
    f.push_back(pick_field(
        "kind",
        "extrude (default): the cross-section `profile` / `profilePoints` swept along the curve (roads, rails, walls, "
        "pipes). repeat: the model `piece` tiled along the curve. cable: tubes hanging between points of the curve.",
        {"extrude", "repeat", "cable"}, "extrude"));
    // ---- extrude
    {
        std::vector<std::string> presets = spline_mesh_profile_names();
        f.push_back(pick_field(
            "profile", "extrude: a preset cross-section (the ones of SplineMesh.profile). Replaced by `profilePoints`.",
            presets, d.profile));
    }
    {
        ModelFieldInfo pp =
            mk("profilePoints", "points2",
               "extrude: your own cross-section, [x, y] points in metres (x towards the right of the direction of the "
               "curve, "
               "y up), listed left to right; replaces `profile`. 2 to 256 points. Left out: the preset.",
               std::nullopt, -kInf, kInf);
        pp.minItems = 2;
        pp.maxItems = int(kSplineExtrudeMaxProfile);
        f.push_back(pp);
    }
    f.push_back(flag("closedProfile",
                     "extrude with `profilePoints`: the outline is a solid (its last point joins its first).",
                     d.closedProfile));
    f.push_back(pick_field("useWidth",
                           "extrude: scale the profile's x by (the width of the curve there) / `referenceWidth`. auto "
                           "(default): on for the "
                           "presets road and path.",
                           {"auto", "on", "off"}, "auto"));
    f.push_back(num("referenceWidth", "extrude: the width a profile is drawn for, metres.", d.referenceWidth, 0.001,
                    kSplineMaxWidth));
    f.push_back(flag("caps", "extrude of a solid profile: close the two ends of an open curve.", d.caps));
    f.push_back(flag("flipFaces", "extrude: reverse every triangle (a ribbon seen from below).", d.flipFaces));
    // ---- repeat
    f.push_back(mk("piece", "string",
                   "repeat: the model tiled along the curve: a project-relative .glb, .gltf or *.model.json. It is an "
                   "input of the bake: "
                   "changing the file makes the baked model stale. (A \"mesh:N\" of a running scene cannot be baked.)",
                   Json("")));
    f.push_back(pick_field("axis", "repeat: the axis the piece is long in.", {"x", "y", "z"}, "z"));
    f.push_back(pick_field(
        "repeatMode",
        "repeat. bend (default): every vertex follows the curve at its own place. place: whole copies at spots.",
        {"bend", "place"}, "bend"));
    f.push_back(pick_field("fit",
                           "repeat. stretch (default): whole pieces fill the range exactly. keepSize: pieces keep "
                           "their size and leave a gap.",
                           {"stretch", "keepSize"}, "stretch"));
    f.push_back(num("spacing", "repeat: metres between pieces; 0 = end to end.", d.spacing, 0, 100000));
    f.push_back(flag("centered", "repeat with fit keepSize: split the remainder between the two ends.", d.centered));
    f.push_back(whole("seed", "repeat: seed of the jitter. The same seed gives the same mesh.", d.seed, 0, 2147483647));
    f.push_back(
        num("jitterSide", "repeat: each piece moves sideways by up to this many metres.", d.jitterSide, 0, 1000));
    f.push_back(num("jitterUp", "repeat: each piece moves up or down by up to this many metres.", d.jitterUp, 0, 1000));
    f.push_back(
        num("jitterYaw", "repeat (place): each piece turns about up by up to this many degrees.", d.jitterYaw, 0, 180));
    f.push_back(num("jitterScale", "repeat (place): each piece is scaled by 1 plus or minus up to this fraction.",
                    d.jitterScale, 0, 0.99));
    // ---- cable
    f.push_back(num("sag",
                    "cable: how far the lowest point hangs below the straight line, metres (or a fraction of the span "
                    "with sagIsRatio).",
                    d.sag, 0, 10000));
    f.push_back(flag("sagIsRatio", "cable: `sag` is a fraction of the span.", d.sagIsRatio));
    f.push_back(num("radius", "cable: radius of the tube in metres.", d.radius, 0.0001, 100));
    f.push_back(whole("sides", "cable: sides of the tube.", d.sides, 3, 64));
    f.push_back(whole("segments", "cable: pieces each cable is cut into.", d.segments, 1, 256));
    f.push_back(num("everyMetres", "cable: an anchor every this many metres along the curve; 0 = at the points.",
                    d.everyMetres, 0, 1000000));
    f.push_back(pick_field("cableShape", "cable: catenary (default, a hanging chain) or parabola.",
                           {"catenary", "parabola"}, "catenary"));
    // ---- common
    f.push_back(
        num("uScale", "Texture repeats per metre across (extrude) or round (cable).", d.uScale, -100000, 100000));
    f.push_back(
        num("vScale",
            "Texture repeats per metre along the curve (extrude, cable); v is the arc length in metres times this.",
            d.vScale, -100000, 100000));
    f.push_back(pick_field(
        "sampling",
        "extrude: adaptive (default) puts a ring at least every `maxStep` metres and more where the curve bends; fixed "
        "puts one every `step` metres at most.",
        {"adaptive", "fixed"}, "adaptive"));
    f.push_back(num("maxStep", "adaptive sampling: the most metres between two rings.", d.maxStep, 0.01, 10000));
    f.push_back(num("maxAngleDeg", "adaptive sampling: the most degrees the tangent turns between two rings.",
                    d.maxAngleDeg, 0.01, 180));
    f.push_back(num("step", "fixed sampling: metres between rings.", d.step, 0.01, 10000));
    f.push_back(num("rangeStart", "Metres along the curve where the mesh starts.", d.rangeStart, 0, kInf));
    f.push_back(num("rangeEnd", "Metres along the curve where the mesh ends; -1 = the end of the curve.", d.rangeEnd,
                    -1, kInf));
    return {"spline", "primitive",
            "A mesh along a curve: a road, a path, a rail, a wall, a fence, a pipe, a row of posts or a hanging cable. "
            "The fields are those of "
            "the `Spline` and `SplineMesh` components with the same names and defaults, and the mesh is made by the "
            "same code, so "
            "`spline.bake_mesh` writes the document of a SplineMesh entity and the baked model is the mesh the entity "
            "draws, vertex for "
            "vertex. The curve is in the model's space (metres); `align` places the result vertically. The uvs are in "
            "metres "
            "(u across, v along the curve, times `uScale` and `vScale`). It is a primitive: it can be wrapped in a "
            "modifier, and "
            "`gameReady` makes its LODs and collider like those of any model.",
            std::move(f)};
}

bool model_spline_op_has_field(const std::string& key) {
    const auto& names = field_names();
    return std::find(names.begin(), names.end(), key) != names.end();
}

ModelSplineOp model_spline_op_read(const Json& p) {
    ModelSplineOp op;
    Spline& s = op.spline;
    SplineMesh& m = op.mesh;
    if (p.contains("points")) s.points = p["points"];
    s.closed = boo(p, "closed", s.closed);
    s.space = pick<SplineSpace>(p, "space", {"3d", "2d"});
    s.width = flt(p, "width", s.width);
    if (p.contains("up") && p["up"].is_array() && p["up"].size() == 3)
        s.up = {p["up"][0].get<float>(), p["up"][1].get<float>(), p["up"][2].get<float>()};
    m.kind = pick<SplineMeshKind>(p, "kind", {"extrude", "repeat", "cable"});
    if (p.contains("profile") && p["profile"].is_string()) m.profile = p["profile"].get<std::string>();
    if (p.contains("profilePoints") && p["profilePoints"].is_array()) m.profilePoints = p["profilePoints"];
    m.closedProfile = boo(p, "closedProfile", m.closedProfile);
    m.useWidth = pick<SplineMeshWidth>(p, "useWidth", {"auto", "on", "off"});
    m.referenceWidth = flt(p, "referenceWidth", m.referenceWidth);
    m.caps = boo(p, "caps", m.caps);
    m.flipFaces = boo(p, "flipFaces", m.flipFaces);
    if (p.contains("piece") && p["piece"].is_string()) m.piece = p["piece"].get<std::string>();
    m.axis = pick<SplineAxis>(p, "axis", {"x", "y", "z"});
    m.repeatMode = pick<SplineMeshRepeatMode>(p, "repeatMode", {"bend", "place"});
    m.fit = pick<SplineRepeatFit>(p, "fit", {"stretch", "keepSize"});
    m.spacing = flt(p, "spacing", m.spacing);
    m.centered = boo(p, "centered", m.centered);
    m.seed = inte(p, "seed", m.seed);
    m.jitterSide = flt(p, "jitterSide", m.jitterSide);
    m.jitterUp = flt(p, "jitterUp", m.jitterUp);
    m.jitterYaw = flt(p, "jitterYaw", m.jitterYaw);
    m.jitterScale = flt(p, "jitterScale", m.jitterScale);
    m.sag = flt(p, "sag", m.sag);
    m.sagIsRatio = boo(p, "sagIsRatio", m.sagIsRatio);
    m.radius = flt(p, "radius", m.radius);
    m.sides = inte(p, "sides", m.sides);
    m.segments = inte(p, "segments", m.segments);
    m.everyMetres = flt(p, "everyMetres", m.everyMetres);
    m.cableShape = pick<SplineCableShape>(p, "cableShape", {"catenary", "parabola"});
    m.uScale = flt(p, "uScale", m.uScale);
    m.vScale = flt(p, "vScale", m.vScale);
    m.sampling = pick<SplineSampling>(p, "sampling", {"adaptive", "fixed"});
    m.maxStep = flt(p, "maxStep", m.maxStep);
    m.maxAngleDeg = flt(p, "maxAngleDeg", m.maxAngleDeg);
    m.step = flt(p, "step", m.step);
    m.rangeStart = flt(p, "rangeStart", m.rangeStart);
    m.rangeEnd = flt(p, "rangeEnd", m.rangeEnd);
    return op;
}

std::vector<WorldProblem> model_spline_op_problems(const ModelSplineOp& op) {
    std::vector<WorldProblem> out;
    for (WorldProblem& w : spline_problems(op.spline)) {
        if (!w.error) continue;  // a warning of the component (an unused handle) does not stop a bake
        if (w.pointer.empty() || w.pointer[0] != '/') w.pointer = "/points";
        out.push_back(std::move(w));
    }
    if (op.spline.closed && op.spline.points.is_array() && op.spline.points.size() < 3)
        out.push_back({true, "/closed",
                       "a closed curve needs at least 3 points, it has " + std::to_string(op.spline.points.size()),
                       "Add points, or set `closed` to false."});
    for (WorldProblem& w : spline_mesh_problems(op.mesh)) {
        if (!w.error) continue;
        out.push_back(std::move(w));
    }
    if (op.mesh.kind == SplineMeshKind::Repeat && !op.mesh.piece.empty()) {
        const std::string lower = to_lower(op.mesh.piece);
        if (!lower.ends_with(".glb") && !lower.ends_with(".gltf") && !lower.ends_with(".model.json"))
            out.push_back({true, "/piece", "`piece` '" + op.mesh.piece + "' is not a model file",
                           "Use a project-relative .glb, .gltf or *.model.json. A \"mesh:N\" made by a script exists "
                           "only while the scene "
                           "runs, so it cannot be baked."});
    }
    return out;
}

Result<MeshData> model_spline_op_mesh(const ModelSplineOp& op, const MeshData* piece) {
    auto opts = spline_mesh_options(op.mesh);
    if (!opts.ok()) return opts.error();
    const SplineCurve curve = build_spline_curve(op.spline);
    if (opts.value().kind == SplineMeshKind::Extrude) return spline_extrude(curve, opts.value().extrude);
    if (opts.value().kind == SplineMeshKind::Repeat) {
        if (!piece)
            return make_error("a repeat has no piece to tile", "Set `piece` to a .glb/.gltf or a *.model.json.");
        return spline_repeat(curve, *piece, opts.value().repeat);
    }
    return spline_cable(curve, opts.value().cable);
}

}  // namespace fa
