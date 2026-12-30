// SplineMesh: reflection (the doc strings are the documentation AIs read), the presets of the profile, the parsing of the fields into the
// options of the kernels (model_spline.h) and the validator the scene loader calls. The mesh itself is made by the runtime system
// (fa/runtime/spline_mesh_system.h) and by the bake command.
#include "fa/scene/spline_mesh.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

bool finite(float v) { return std::isfinite(v); }

std::vector<Vec2> ngon(int n, float radius, float centreY) {
    std::vector<Vec2> out;
    for (int i = 0; i < n; ++i) {
        const float a = float(i) * 6.2831853f / float(n);
        out.push_back({radius * det::cos(a), centreY + radius * det::sin(a)});
    }
    return out;
}

std::string describe(const Json& j) {
    const std::string s = j.dump();
    return s.size() > 60 ? s.substr(0, 57) + "..." : s;
}

void problem(std::vector<WorldProblem>& out, bool error, std::string pointer, std::string message, std::string hint) {
    out.push_back({error, std::move(pointer), std::move(message), std::move(hint)});
}

// profilePoints: [[x, y], ...]. Reports every wrong entry (when `issues` is given) and returns the points that are right.
std::vector<Vec2> read_profile_points(const Json& j, std::vector<WorldProblem>* issues) {
    std::vector<Vec2> out;
    if (!j.is_array()) {
        if (issues)
            problem(*issues, true, "/profilePoints", "SplineMesh.profilePoints must be a list, got " + describe(j),
                    "Write [[x, y], ...] in metres, x towards the right of the curve and y up, for example "
                    "[[-2, 0], [2, 0]]; [] uses the preset `profile`.");
        return out;
    }
    for (std::size_t i = 0; i < j.size(); ++i) {
        const Json& e = j[i];
        const std::string at = "/profilePoints/" + std::to_string(i);
        bool ok = e.is_array() && e.size() == 2 && e[0].is_number() && e[1].is_number();
        float x = 0, y = 0;
        if (ok) {
            const double dx = e[0].get<double>(), dy = e[1].get<double>();
            ok = std::isfinite(dx) && std::isfinite(dy) && std::fabs(dx) <= 1.0e5 && std::fabs(dy) <= 1.0e5;
            x = float(dx);
            y = float(dy);
        }
        if (!ok) {
            if (issues)
                problem(*issues, true, at, "SplineMesh.profilePoints[" + std::to_string(i) + "] is " + describe(e),
                        "Each point is [x, y]: two finite numbers in metres (at most 100000 away), for example [1.5, "
                        "0.2].");
            continue;
        }
        out.push_back({x, y});
    }
    return out;
}

}  // namespace

const std::vector<SplineMeshProfile>& spline_mesh_profiles() {
    static const std::vector<SplineMeshProfile> profiles = {
        {"road",
         {{-2.0f, 0.0f}, {2.0f, 0.0f}},
         false,
         "a flat ribbon 4 m wide, its face up (follows the spline's width)",
         true},
        {"path",
         {{-1.0f, -0.03f}, {-0.8f, 0.02f}, {0.8f, 0.02f}, {1.0f, -0.03f}},
         false,
         "a ribbon 2 m wide with soft edges (follows the spline's width)",
         true},
        {"rail",
         {{-0.035f, 0.0f},
          {0.035f, 0.0f},
          {0.035f, 0.04f},
          {0.012f, 0.05f},
          {0.012f, 0.12f},
          {0.035f, 0.13f},
          {0.035f, 0.16f},
          {-0.035f, 0.16f},
          {-0.035f, 0.13f},
          {-0.012f, 0.12f},
          {-0.012f, 0.05f},
          {-0.035f, 0.04f}},
         true,
         "one steel rail, 7 cm wide and 16 cm tall (put two splines 1.435 m apart for a track)",
         false},
        {"wall",
         {{-0.2f, 0.0f}, {-0.2f, 2.4f}, {0.2f, 2.4f}, {0.2f, 0.0f}},
         true,
         "a solid wall 40 cm thick and 2.4 m tall",
         false},
        {"fence",
         {{-0.04f, 0.0f}, {-0.04f, 1.2f}, {0.04f, 1.2f}, {0.04f, 0.0f}},
         true,
         "a solid board 8 cm thick and 1.2 m tall",
         false},
        {"barrier",
         {{-0.3f, 0.0f}, {-0.15f, 0.8f}, {0.15f, 0.8f}, {0.3f, 0.0f}},
         true,
         "a concrete barrier, 60 cm wide at the foot and 80 cm tall",
         false},
        {"kerb",
         {{-0.1f, 0.0f}, {-0.1f, 0.15f}, {0.1f, 0.15f}, {0.1f, 0.0f}},
         true,
         "a kerb 20 cm wide and 15 cm tall",
         false},
        {"pipe", ngon(12, 0.15f, 0.15f), true, "a pipe 30 cm across, lying on the ground", false},
    };
    return profiles;
}

std::vector<std::string> spline_mesh_profile_names() {
    std::vector<std::string> out;
    for (const SplineMeshProfile& p : spline_mesh_profiles()) out.push_back(p.name);
    return out;
}

Result<SplineMeshOptions> spline_mesh_options(const SplineMesh& m) {
    SplineMeshOptions o;
    o.kind = m.kind;
    o.piece = m.piece;
    const double rangeStart = double(m.rangeStart), rangeEnd = double(m.rangeEnd);
    if (m.kind == SplineMeshKind::Extrude) {
        SplineExtrudeOptions& e = o.extrude;
        if (m.profilePoints.is_array() && !m.profilePoints.empty()) {
            std::vector<WorldProblem> issues;
            e.profile = read_profile_points(m.profilePoints, &issues);
            if (!issues.empty())
                return make_error("SplineMesh" + issues.front().pointer + ": " + issues.front().message,
                                  issues.front().hint);
            e.closedProfile = m.closedProfile;
        } else if (!m.profilePoints.is_array()) {
            std::vector<WorldProblem> issues;
            read_profile_points(m.profilePoints, &issues);
            return make_error("SplineMesh" + issues.front().pointer + ": " + issues.front().message,
                              issues.front().hint);
        } else {
            const SplineMeshProfile* found = nullptr;
            for (const SplineMeshProfile& p : spline_mesh_profiles())
                if (p.name == m.profile) found = &p;
            if (!found) {
                const std::vector<std::string> names = spline_mesh_profile_names();
                std::string list;
                for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
                return make_error(std::format("SplineMesh.profile \"{}\" is not a preset{}", m.profile,
                                              did_you_mean(m.profile, names)),
                                  "The presets are " + list +
                                      ". For your own cross-section leave `profile` alone and give "
                                      "`profilePoints`: [[x, y], ...] in metres.");
            }
            e.profile = found->points;
            e.closedProfile = found->closed;
        }
        e.sampling = m.sampling;
        e.maxStep = m.maxStep;
        e.maxAngleDeg = m.maxAngleDeg;
        e.step = m.step;
        e.useWidth = m.useWidth == SplineMeshWidth::On;
        if (m.useWidth == SplineMeshWidth::Auto) {
            e.useWidth = false;
            if (!(m.profilePoints.is_array() && !m.profilePoints.empty()))
                for (const SplineMeshProfile& p : spline_mesh_profiles())
                    if (p.name == m.profile) e.useWidth = p.followsWidth;
        }
        e.referenceWidth = m.referenceWidth;
        e.rangeStart = rangeStart;
        e.rangeEnd = rangeEnd;
        e.uScale = m.uScale;
        e.vScale = m.vScale;
        e.caps = m.caps && e.closedProfile;
        e.flipFaces = m.flipFaces;
    } else if (m.kind == SplineMeshKind::Repeat) {
        SplineRepeatOptions& r = o.repeat;
        r.axis = m.axis;
        r.mode = m.repeatMode == SplineMeshRepeatMode::Bend ? SplineRepeatMode::Bend : SplineRepeatMode::Place;
        r.fit = m.fit;
        r.spacing = m.spacing;
        r.centered = m.centered;
        r.rangeStart = rangeStart;
        r.rangeEnd = rangeEnd;
        r.seed = std::uint32_t(m.seed);
        r.jitterSide = m.jitterSide;
        r.jitterUp = m.jitterUp;
        r.jitterYawDeg = m.jitterYaw;
        r.jitterScale = m.jitterScale;
    } else {
        SplineCableOptions& c = o.cable;
        c.everyMetres = m.everyMetres;
        c.shape = m.cableShape;
        c.sag = m.sag;
        c.sagIsRatio = m.sagIsRatio;
        c.radius = m.radius;
        c.sides = m.sides;
        c.segments = m.segments;
        c.uScale = m.uScale;
        c.vScale = m.vScale;
    }
    o.collision.maxLength = double(m.pieceLength);
    return o;
}

std::vector<WorldProblem> spline_mesh_problems(const SplineMesh& m) {
    std::vector<WorldProblem> out;
    const bool customProfile = m.profilePoints.is_array() && !m.profilePoints.empty();
    if (m.kind == SplineMeshKind::Extrude) {
        if (!m.profilePoints.is_array()) {
            read_profile_points(m.profilePoints, &out);
        } else if (customProfile) {
            const std::vector<Vec2> pts = read_profile_points(m.profilePoints, &out);
            if (m.profilePoints.size() > kSplineExtrudeMaxProfile)
                problem(out, true, "/profilePoints",
                        std::format("SplineMesh.profilePoints has {} points, but the most is {}",
                                    m.profilePoints.size(), kSplineExtrudeMaxProfile),
                        "Use fewer points.");
            else if (out.empty() && pts.size() < 2)
                problem(out, true, "/profilePoints", "SplineMesh.profilePoints needs at least 2 points",
                        "A ribbon is two points, [[-2, 0], [2, 0]]; a solid needs 3 or more with closedProfile true.");
        } else {
            bool known = false;
            for (const SplineMeshProfile& p : spline_mesh_profiles()) known = known || p.name == m.profile;
            if (!known) {
                const std::vector<std::string> names = spline_mesh_profile_names();
                std::string list;
                for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
                problem(out, true, "/profile",
                        std::format("SplineMesh.profile \"{}\" is not a preset{}", m.profile,
                                    did_you_mean(m.profile, names)),
                        "The presets are " + list + "; for your own cross-section give `profilePoints`.");
            }
        }
        if (!(m.referenceWidth > 0.0f) || !finite(m.referenceWidth))
            problem(out, true, "/referenceWidth", std::format("SplineMesh.referenceWidth is {}", m.referenceWidth),
                    "Use the width the profile is drawn for in metres: 4 for the presets.");
        if (m.sampling == SplineSampling::Fixed ? !(m.step > 0.0f) : !(m.maxStep > 0.0f && m.maxAngleDeg > 0.0f))
            problem(out, true, m.sampling == SplineSampling::Fixed ? "/step" : "/maxStep",
                    "SplineMesh sampling needs positive " +
                        std::string(m.sampling == SplineSampling::Fixed ? "`step`" : "`maxStep` and `maxAngleDeg`"),
                    "Use maxStep 2 and maxAngleDeg 10, or sampling \"fixed\" with step 1.");
    } else if (m.kind == SplineMeshKind::Repeat) {
        if (m.piece.empty())
            problem(out, true, "/piece", "SplineMesh kind \"repeat\" has no `piece` to repeat",
                    "Set `piece` to a model: \"assets/models/fence_post.glb\", a *.model.json or a \"mesh:N\" a script "
                    "made.");
        if (m.repeatMode == SplineMeshRepeatMode::Bend && (m.jitterYaw != 0.0f || m.jitterScale != 0.0f))
            problem(
                out, true, m.jitterYaw != 0.0f ? "/jitterYaw" : "/jitterScale",
                "jitterYaw and jitterScale need repeatMode \"place\": a piece bent along the curve has no spot to turn "
                "or scale about",
                "Use jitterSide / jitterUp with bend, or set repeatMode to \"place\".");
        if (!(m.spacing >= 0.0f))
            problem(out, true, "/spacing", std::format("SplineMesh.spacing is {}", m.spacing),
                    "Metres between pieces, 0 or more.");
    } else {
        if (!(m.radius > 0.0f))
            problem(out, true, "/radius", std::format("SplineMesh.radius is {}", m.radius),
                    "The radius of the cable in metres, above 0 (0.02 is a wire).");
        if (m.sides < 3 || m.sides > 64)
            problem(out, true, "/sides", std::format("SplineMesh.sides is {}", m.sides),
                    "Use 3 to 64 (6 is enough for a wire).");
        if (m.segments < 1 || m.segments > 256)
            problem(out, true, "/segments", std::format("SplineMesh.segments is {}", m.segments),
                    "Use 1 to 256 (12 default).");
    }
    if (m.rangeEnd >= 0.0f && m.rangeEnd <= m.rangeStart)
        problem(out, true, "/rangeEnd",
                std::format("SplineMesh.rangeEnd {} is not above rangeStart {}", m.rangeEnd, m.rangeStart),
                "The range is [rangeStart, rangeEnd] metres along the spline; rangeEnd -1 means \"to the end\".");
    if ((m.collider == SplineMeshCollider::Pieces || m.collider == SplineMeshCollider::Segments) &&
        !(m.pieceLength > 0.0f))
        problem(out, true, "/pieceLength", std::format("SplineMesh.pieceLength is {}", m.pieceLength),
                "Metres of the spline one convex collider covers, above 0 (4 default).");
    if (m.kind != SplineMeshKind::Repeat && !m.piece.empty())
        problem(out, false, "/piece", "SplineMesh.piece is only used by kind \"repeat\"",
                "Set kind to \"repeat\", or clear `piece`.");
    return out;
}

void register_spline_mesh_components(TypeRegistry& r) {
    std::string presets;
    for (const SplineMeshProfile& p : spline_mesh_profiles()) presets += "\"" + p.name + "\" (" + p.what + "), ";
    r.add<SplineMesh>(
         "SplineMesh",
         "A mesh that follows a Spline: a road, a path, a rail, a wall, a fence, a pipe (kind \"extrude\": a "
         "cross-section "
         "swept along the curve), a model repeated along it (kind \"repeat\": fence posts, a rail piece, lamps) or "
         "hanging "
         "cables (kind \"cable\": wires between poles). Put it on the entity of the Spline, or point `spline` at "
         "another "
         "one. The engine makes the mesh as a child of the spline's entity (never saved, not in the Hierarchy) and "
         "makes it "
         "again whenever the spline or this component is edited (scene.set_component, entity.set, the editor's gizmos, "
         "a "
         "script): nothing is rebuilt while neither changes. `collider` adds physics: \"mesh\" is one static mesh "
         "collider "
         "(exact, cheapest to set up), \"pieces\" one convex collider per `pieceLength` metres of the curve (what a "
         "character controller and moving bodies like best). Unlike a MeshRenderer the mesh is rebuilt at run time, so "
         "the scene file stays small; `scene.save` keeps this component and its settings, not the vertices. "
         "Deterministic: "
         "the same spline and settings give the same mesh bytes (docs/modeling/MODELING_SPLINES.md).",
         "Scene")
        .field("enabled", &SplineMesh::enabled, "false: no mesh (the one that exists is removed).")
        .field("spline", &SplineMesh::spline,
               "The entity with the Spline to follow. Empty (default) = this entity. The mesh is made in that "
               "spline's local space and is its child, so moving or turning the spline entity carries the mesh.")
        .enum_field(
            "kind", &SplineMesh::kind, {"extrude", "repeat", "cable"},
            "extrude (default): the cross-section `profile` / `profilePoints` swept along the curve (roads, rails, "
            "walls, pipes). repeat: the model `piece` tiled along the curve. cable: tubes hanging between points "
            "of the curve.")
        .field("profile", &SplineMesh::profile,
               ("extrude: a preset cross-section in metres. " + presets +
                "Default \"road\". Ignored when `profilePoints` is not empty.")
                   .c_str())
        .field(
            "profilePoints", &SplineMesh::profilePoints,
            "extrude: your own cross-section, a list of [x, y] in metres: x towards the right of the direction of the "
            "curve, y up (a ribbon facing up lists its points from left to right). 2 to 256 points. [] (default) = use "
            "`profile`. Example, a road with a raised edge: [[-2, 0.1], [-1.9, 0], [1.9, 0], [2, 0.1]].")
        .elements("vec2")
        .field(
            "closedProfile", &SplineMesh::closedProfile,
            "Only with `profilePoints`: true = the outline is a solid (a wall, a pipe); its faces look outwards. false "
            "(default) = a ribbon seen from its left side. The presets set it themselves.")
        .enum_field(
            "useWidth", &SplineMesh::useWidth, {"auto", "on", "off"},
            "extrude: whether the profile's x is multiplied by (the Spline's width at that point) / "
            "`referenceWidth`, so the road is as wide as the spline says, also where its points have their own "
            "`width` (a river that widens). The height is never scaled. auto (default): on for the presets \"road\" "
            "and \"path\", off for the solid ones and for `profilePoints`.")
        .field("referenceWidth", &SplineMesh::referenceWidth,
               "The spline width at which the profile has exactly the size it was drawn with, metres. Default 4 (the "
               "presets are drawn for 4 m and the Spline's default width is 4). Only used when `useWidth` is on.")
        .range(0.001f, kSplineMaxWidth)
        .field(
            "caps", &SplineMesh::caps,
            "extrude with a closed profile on a curve that is not a loop: close both ends of the solid (a wall ends in "
            "a face). Ignored for a ribbon and for a loop. Default true.")
        .field("flipFaces", &SplineMesh::flipFaces,
               "extrude: turn every face over (a ribbon seen from below, a tunnel seen from inside).")
        .asset_field(
            "piece", &SplineMesh::piece, "mesh",
            "repeat: the model that is tiled: a project-relative .glb/.gltf, a *.model.json document, or the id "
            "(\"mesh:3\") of a mesh a script made. Its length is its extent along `axis`.")
        .enum_field(
            "axis", &SplineMesh::axis, {"x", "y", "z"},
            "repeat: the direction of travel of the piece, the axis it is long in. Default z. The piece's up is the "
            "next axis (z: y, x: z, y: x), so it is turned, never mirrored.")
        .enum_field(
            "repeatMode", &SplineMesh::repeatMode, {"bend", "place"},
            "repeat. bend (default): every vertex of the piece follows the curve at its own place (rails and walls "
            "that curve; the piece needs vertices along its length to bend). place: whole copies, each one put at a "
            "spot with the curve's direction there (posts, lamps, bollards).")
        .enum_field(
            "fit", &SplineMesh::fit, {"stretch", "keepSize"},
            "repeat. stretch (default): whole pieces fill the range exactly (bend scales each piece along its axis, "
            "place spreads them evenly). keepSize: pieces keep their size and leave the remainder as a gap.")
        .field("spacing", &SplineMesh::spacing, "repeat: metres between pieces. 0 = end to end. Default 0.")
        .range(0, 100000)
        .field("centered", &SplineMesh::centered, "repeat with fit keepSize: split the remainder between the two ends.")
        .field(
            "seed", &SplineMesh::seed,
            "repeat: the number the jitter is made from. The same seed gives the same mesh on every machine; change it "
            "for another variation.")
        .field("jitterSide", &SplineMesh::jitterSide,
               "repeat: each piece moves sideways by up to this many metres (both ways).")
        .range(0, 1000)
        .field("jitterUp", &SplineMesh::jitterUp, "repeat: each piece moves up or down by up to this many metres.")
        .range(0, 1000)
        .field("jitterYaw", &SplineMesh::jitterYaw,
               "repeat with repeatMode place: each piece turns about the curve's up by up to this many degrees.")
        .range(0, 180)
        .field("jitterScale", &SplineMesh::jitterScale,
               "repeat with repeatMode place: each piece is scaled by 1 plus or minus up to this (0.2 = 80% to 120%).")
        .range(0, 0.99f)
        .field("sag", &SplineMesh::sag,
               "cable: how far the lowest point hangs below the middle of the straight line between two anchors, "
               "metres (or "
               "a fraction of that distance with sagIsRatio). Default 0.5.")
        .range(0, 10000)
        .field("sagIsRatio", &SplineMesh::sagIsRatio,
               "cable: `sag` is a fraction of the span (0.05 = 5%) instead of metres.")
        .field("radius", &SplineMesh::radius, "cable: radius of the tube in metres. Default 0.02.")
        .range(0.0001f, 100)
        .field("sides", &SplineMesh::sides, "cable: sides of the tube, 3 to 64. Default 6.")
        .range(3, 64)
        .field("segments", &SplineMesh::segments, "cable: pieces each cable is cut into, 1 to 256. Default 12.")
        .range(1, 256)
        .field("everyMetres", &SplineMesh::everyMetres,
               "cable: a cable runs between anchors every this many metres along the spline (a pole every 30 m). 0 "
               "(default) = the anchors are the spline's points.")
        .range(0, 1000000)
        .enum_field(
            "cableShape", &SplineMesh::cableShape, {"catenary", "parabola"},
            "cable: catenary (default) is the hanging chain, a cable under its own weight; parabola is the cheaper "
            "curve of a loaded suspension cable.")
        .asset_field("material", &SplineMesh::material, "material",
                     "Project-relative *.material.json for the mesh, or \"\" (default) for the standard material.")
        .asset_field("texture", &SplineMesh::texture, "texture",
                     "Base colour texture of the mesh (the asphalt, the bricks). \"\" = none. extrude and cable: its "
                     "u runs across the profile and v along the curve, in metres times uScale and vScale.")
        .field("color", &SplineMesh::color, "Base colour, multiplied with the texture. Default white.")
        .field("uScale", &SplineMesh::uScale,
               "extrude and cable: texture repeats per metre across the profile (u). 1 = one repeat per metre.")
        .field("vScale", &SplineMesh::vScale, "extrude and cable: texture repeats per metre along the curve (v).")
        .enum_field(
            "sampling", &SplineMesh::sampling, {"adaptive", "fixed"},
            "extrude: where the rings of the mesh are. adaptive (default): a ring at least every `maxStep` metres "
            "and more where the curve bends (`maxAngleDeg` between two rings). fixed: evenly, one every `step` metres "
            "at most. The rings do not depend on the profile, so a road and its kerb with the same settings share "
            "them.")
        .field("maxStep", &SplineMesh::maxStep, "adaptive sampling: the most metres between two rings. Default 2.")
        .range(0.01f, 10000)
        .field("maxAngleDeg", &SplineMesh::maxAngleDeg,
               "adaptive sampling: the most degrees the curve may turn between two rings. Default 10.")
        .range(0.01f, 180)
        .field("step", &SplineMesh::step, "fixed sampling: metres between rings. Default 1.")
        .range(0.01f, 10000)
        .field("rangeStart", &SplineMesh::rangeStart,
               "extrude and repeat: the mesh starts this many metres along the spline. Default 0.")
        .range(0, 1.0e7f)
        .field("rangeEnd", &SplineMesh::rangeEnd,
               "extrude and repeat: the mesh ends this many metres along the spline. -1 (default) = the end of it.")
        .range(-1, 1.0e7f)
        .enum_field(
            "collider", &SplineMesh::collider, {"none", "mesh", "pieces", "segments"},
            "none (default): the mesh has no physics. mesh: one static mesh collider of the whole mesh (exact; a "
            "static body only, nothing falls through it). pieces: a static convex collider for every `pieceLength` "
            "metres of the spline (at most 64; a longer spline gets longer pieces). segments: one static MESH collider "
            "(exact, concave: a road with kerbs, a bridge) for every `pieceLength` metres of the spline, at most 128 "
            "(a "
            "longer spline gets longer segments): a long road is many small bodies, so the physics broadphase only "
            "looks at the stretch near a body, and a segment that did not change in an edit is not rebuilt. "
            "While you drag the spline in the editor the mesh follows at once and the colliders a few times a "
            "second, and once more when you stop.")
        .field("pieceLength", &SplineMesh::pieceLength,
               "collider pieces and segments: metres of the spline one collider covers. Default 4. Raised when the "
               "spline is "
               "longer than 64 pieces (128 segments) would cover.")
        .range(0.1f, 10000)
        .field("castShadows", &SplineMesh::castShadows, "false: the mesh casts no shadow. Default true.")
        .field("inGroundTexture", &SplineMesh::inGroundTexture,
               "For a road or a path lying on a terrain with groundTexture on: the mesh is composed into the terrain's "
               "texture instead of drawn over it (MeshRenderer.inGroundTexture of the generated mesh). Default false.");
}

}  // namespace fa
