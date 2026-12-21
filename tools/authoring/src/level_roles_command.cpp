// level.roles (M113, package 3a, docs/modeling/MODELING_LEVELS.md, "Surface roles"): what every surface of a level is for (floor, wall,
// ceiling, tread, riser, ground, trim), the wall spans with their openings, the floor regions, the corners, the trim placements and the
// slots whose texel density is off. Read-only: it folds the level in memory and writes nothing. level.texture and level.kit_fit use the
// same analysis (engine/scene/include/fa/scene/level_roles.h).
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/level_roles.h"

namespace fa {

namespace {

constexpr std::size_t kMaxListed = 2000;  // entries of one list in the answer (the counts always cover everything)

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint, Json::object({{"pointer", pointer}}));
}

double r3(double v) { return std::round(v * 1000.0) / 1000.0; }
Json vec3(Vec3 v) { return Json::array({r3(v.x), r3(v.y), r3(v.z)}); }

Json bounds_json(Vec3 a, Vec3 b) { return Json::object({{"min", vec3(a)}, {"max", vec3(b)}}); }

// Adds `item` to `list` up to kMaxListed entries; `count` always counts.
struct Capped {
    Json list = Json::array();
    std::size_t count = 0;
    void add(Json item) {
        if (count++ < kMaxListed) list.push_back(std::move(item));
    }
};

// A project-relative, existing *.level.json path (never an absolute path: a read stays in the project).
std::string level_path(const Json& a) {
    constexpr const char* kExample = "levels/hall.level.json";
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        bad("/path", "is missing or not a string.", std::string("Pass the level document, e.g. \"") + kExample + "\".");
    const std::string raw = a["path"].get<std::string>();
    if (fs::is_absolute(raw))
        bad("/path", "'" + raw + "' is an absolute path.",
            std::string("Use a path inside the project, e.g. \"") + kExample + "\".");
    auto norm = fs::normalize_checked(raw);
    if (!norm.ok()) bad("/path", norm.error().message, norm.error().hint);
    if (!ends_with(to_lower(norm.value()), ".level.json"))
        bad("/path", "'" + norm.value() + "' is not a .level.json file name.",
            std::string("The file name ends in .level.json, e.g. ") + kExample + ".");
    return norm.value();
}

double number_arg(const Json& a, const char* key, double lo, double hi, double dflt) {
    if (!a.contains(key) || a[key].is_null()) return dflt;
    const std::string pointer = std::string("/") + key;
    if (!a[key].is_number())
        bad(pointer, "must be a number, got " + describe_json_value(a[key]) + ".",
            "Pass a number from " + std::to_string(int(lo)) + " to " + std::to_string(int(hi)) + ", e.g. " +
                std::to_string(int(dflt)) + ".");
    const double v = a[key].get<double>();
    if (!(v >= lo && v <= hi))
        bad(pointer, "is " + std::to_string(v) + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Pass a number in that range.");
    return v;
}

Json surface_json(const LevelRoles& roles, std::size_t index) {
    const LevelSurface& s = roles.surfaces[index];
    Json j = Json::object({{"index", index},
                           {"role", level_role_name(s.role)},
                           {"brush", s.brushId},
                           {"face", s.faceKey},
                           {"slot", s.slot},
                           {"area", r3(s.area)},
                           {"triangles", s.triangles},
                           {"normal", vec3(s.normal)},
                           {"bounds", bounds_json(s.bmin, s.bmax)},
                           {"nearOpening", s.nearOpening}});
    j["heightAboveFloor"] = s.heightAboveFloor ? Json(r3(*s.heightAboveFloor)) : Json(nullptr);
    if (s.span >= 0) j["span"] = s.span;
    if (s.region >= 0) j["region"] = s.region;
    return j;
}

Json cmd_roles(const Json& a) {
    const std::string path = level_path(a);
    if (!fs::exists(path))
        throw CommandError("not_found", "Level document '" + path + "' does not exist.",
                           "Level documents are *.level.json files; list the project's with fs.list.");
    auto loaded = load_level_doc(path);
    if (!loaded.ok())
        throw CommandError("invalid_argument", loaded.error().message,
                           loaded.error().hint.empty() ? "Fix the file." : loaded.error().hint);
    const LevelDoc& doc = loaded.value();

    // the brushes to report on
    std::set<std::size_t> wanted;
    if (a.contains("brushes") && !a["brushes"].is_null()) {
        if (!a["brushes"].is_array())
            bad("/brushes", "must be a list of brush ids, got " + describe_json_value(a["brushes"]) + ".",
                "E.g. [\"floor1\", \"wall2\"]; level.info lists the ids.");
        std::vector<std::string> ids;
        for (const LevelBrush& b : doc.brushes) ids.push_back(b.id);
        std::size_t i = 0;
        for (const Json& v : a["brushes"]) {
            const std::string pointer = "/brushes/" + std::to_string(i++);
            if (!v.is_string())
                bad(pointer, "must be a brush id (text), got " + describe_json_value(v) + ".",
                    "Pass the id as text, e.g. \"floor1\"; level.info lists the ids.");
            const int at = level_brush_index(doc, v.get<std::string>());
            if (at < 0)
                bad(pointer, "the level has no brush '" + v.get<std::string>() + "'.",
                    "Brush ids: " + (ids.empty() ? std::string("(none)") : did_you_mean(v.get<std::string>(), ids)));
            wanted.insert(std::size_t(at));
        }
    }
    LevelRoleOptions opt;
    opt.slopeLimitDeg = float(number_arg(a, "slopeLimitDeg", 0.0, 89.0, double(kLevelRoleSlopeLimitDeg)));
    opt.stepMaxHeight = float(number_arg(a, "stepMaxHeight", 0.0, 2.0, double(kLevelRoleStepMaxHeight)));
    const double styleTexels = number_arg(a, "texelsPerMetre", 0.0, 8192.0, 0.0);

    auto analysed = level_surface_roles(doc, opt);
    if (!analysed.ok())
        throw CommandError("failed", path + ": " + analysed.error().message,
                           analysed.error().hint.empty() ? "Run level.check on the level." : analysed.error().hint);
    const LevelRoles& roles = analysed.value();
    auto keep = [&](std::size_t brushIndex) { return wanted.empty() || wanted.count(brushIndex) > 0; };

    Json out = Json::object({{"path", path}, {"triangles", roles.triangles}});
    // totals by role
    double byRole[int(LevelRole::Trim) + 1] = {};
    for (const LevelSurface& s : roles.surfaces) byRole[int(s.role)] += s.area;
    Json totals = Json::object();
    for (int r = 0; r <= int(LevelRole::Trim); ++r) totals[level_role_name(LevelRole(r))] = r3(byRole[r]);
    out["areaByRole"] = totals;
    out["slopeLimitDeg"] = r3(double(opt.slopeLimitDeg));
    out["stepMaxHeight"] = r3(double(opt.stepMaxHeight));

    // roles per brush face
    Capped brushes;
    const std::vector<LevelFaceRole> faces = level_face_roles(doc, roles);
    std::size_t brushIndex = std::size_t(-1);
    Json current;
    for (const LevelFaceRole& f : faces) {
        if (!keep(f.brushIndex)) continue;
        if (f.brushIndex != brushIndex) {
            if (brushIndex != std::size_t(-1)) brushes.add(current);
            brushIndex = f.brushIndex;
            const LevelBrush& b = doc.brushes[brushIndex];
            current = Json::object({{"id", b.id}, {"kind", level_kind_name(b.kind)}, {"faces", Json::array()}});
        }
        Json fj = Json::object({{"key", f.faceKey}, {"slot", f.slot}, {"area", r3(f.area)}, {"surfaces", f.surfaces}});
        fj["role"] = f.role ? Json(level_role_name(*f.role)) : Json("hidden");
        if (f.areaByRole.size() > 1) {
            Json split = Json::object();
            for (const auto& [role, area] : f.areaByRole) split[level_role_name(role)] = r3(area);
            fj["areaByRole"] = split;
        }
        current["faces"].push_back(std::move(fj));
    }
    if (brushIndex != std::size_t(-1)) brushes.add(current);
    out["brushes"] = brushes.list;
    out["brushCount"] = brushes.count;

    // surfaces of the reported brushes
    Capped surfaces;
    for (std::size_t i = 0; i < roles.surfaces.size(); ++i)
        if (keep(roles.surfaces[i].brushIndex)) surfaces.add(surface_json(roles, i));
    out["surfaces"] = surfaces.list;
    out["surfaceCount"] = surfaces.count;

    Capped spans;
    for (std::size_t i = 0; i < roles.spans.size(); ++i) {
        const LevelWallSpan& s = roles.spans[i];
        Json openings = Json::array();
        for (const LevelOpening& o : s.openings)
            openings.push_back(Json::object({{"kind", o.door ? "door" : "window"},
                                             {"uMin", r3(o.uMin)},
                                             {"uMax", r3(o.uMax)},
                                             {"yMin", r3(o.yMin)},
                                             {"yMax", r3(o.yMax)},
                                             {"width", r3(o.width())},
                                             {"height", r3(o.height())}}));
        Json surf = Json::array();
        for (std::size_t si : s.surfaces) surf.push_back(si);
        spans.add(Json::object({{"index", i},
                                {"facing", vec3(s.normal)},
                                {"along", vec3(s.along)},
                                {"origin", vec3(s.origin)},
                                {"length", r3(s.length)},
                                {"height", r3(s.height)},
                                {"area", r3(s.area)},
                                {"bounds", bounds_json(s.bmin, s.bmax)},
                                {"reveal", s.reveal},
                                {"openings", openings},
                                {"surfaces", surf}}));
    }
    out["wallSpans"] = spans.list;
    out["wallSpanCount"] = spans.count;

    Capped regions;
    for (std::size_t i = 0; i < roles.regions.size(); ++i) {
        const LevelRegion& g = roles.regions[i];
        Json surf = Json::array();
        for (std::size_t si : g.surfaces) surf.push_back(si);
        regions.add(Json::object({{"index", i},
                                  {"role", level_role_name(g.role)},
                                  {"area", r3(g.area)},
                                  {"normal", vec3(g.normal)},
                                  {"bounds", bounds_json(g.bmin, g.bmax)},
                                  {"surfaces", surf}}));
    }
    out["regions"] = regions.list;
    out["regionCount"] = regions.count;

    Capped corners;
    for (const LevelCorner& c : roles.corners)
        corners.add(Json::object({{"kind", c.kind == LevelCornerKind::Inner ? "inner" : "outer"},
                                  {"base", vec3(c.base)},
                                  {"height", r3(c.height)},
                                  {"spans", Json::array({c.spanA, c.spanB})}}));
    out["corners"] = corners.list;
    out["cornerCount"] = corners.count;

    Capped trims;
    for (const LevelTrim& t : roles.trims) {
        Json tj = Json::object({{"kind", level_trim_kind_name(t.kind)},
                                {"start", vec3(t.start)},
                                {"end", vec3(t.end)},
                                {"length", r3(t.length)},
                                {"facing", vec3(t.facing)},
                                {"span", t.span}});
        if (t.otherSpan >= 0) tj["otherSpan"] = t.otherSpan;
        if (t.opening >= 0) tj["opening"] = t.opening;
        trims.add(std::move(tj));
    }
    out["trims"] = trims.list;
    out["trimCount"] = trims.count;

    // texel density
    const float target = level_texel_target(doc, styleTexels > 0.0 ? std::optional<double>(styleTexels) : std::nullopt);
    out["texelsPerMetre"] = r3(target);
    const LevelTextureSizeOf sizeOf = [](const LevelMaterial& m) -> std::optional<LevelTextureSize> {
        if (m.texture.empty() || fs::is_absolute(m.texture) || !fs::normalize_checked(m.texture).ok())
            return std::nullopt;
        auto size = texture_size(m.texture);
        if (!size.ok()) return std::nullopt;
        return LevelTextureSize{size->width, size->height};
    };
    Json density = Json::array();
    for (const LevelDensityIssue& is : level_density_issues(doc, sizeOf, target))
        density.push_back(
            Json::object({{"slot", is.slot},
                          {"slotIndex", is.slotIndex},
                          {"texelsU", r3(is.texelsU)},
                          {"texelsV", r3(is.texelsV)},
                          {"wanted", r3(is.wanted)},
                          {"suggestedScale", Json::array({r3(is.suggestedScale.x), r3(is.suggestedScale.y)})},
                          {"suggestedMetresPerTile", r3(is.suggestedMetresPerTile)},
                          {"message", is.message},
                          {"hint", is.hint}}));
    out["densityIssues"] = density;
    Json notes = Json::array();
    for (const std::string& n : roles.notes) notes.push_back(n);
    out["notes"] = notes;
    return out;
}

}  // namespace

void register_level_roles_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"level.roles",
         "Report what every surface of a level document is for: floor, wall, ceiling, step, ground, trim, with wall "
         "spans, openings, trim placements and texel-density problems.",
         "Folds the brushes of a *.level.json in memory (nothing is written) and classifies every surface of the built "
         "level from its normal (the slope limit, 45 degrees like the character controller's) and what it touches. "
         "Run it before texturing: it is what level.texture and level.kit_fit read, so you see what they will see. "
         "Example: level.roles {\"path\":\"levels/hall.level.json\"}" FA_COMMAND_DETAILS
         "Result: {path, triangles, areaByRole {floor, wall, ceiling, tread, riser, ground, trim: square metres}, "
         "slopeLimitDeg, stepMaxHeight, brushes [{id, kind, faces [{key, slot, area, surfaces, role (the role with the "
         "most area, or \"hidden\" when the face is inside another brush or cut away: nothing to texture), "
         "areaByRole? (only when the face has more than one role)}]}], surfaces [{index, role, brush, face, slot, "
         "area, triangles, normal, bounds, heightAboveFloor (metres above the floor below, null when there is none), "
         "nearOpening, span?, region?}] (a surface is one connected, flat piece of one brush face: the unit you "
         "address with faceMaterials {brush, face}), wallSpans [{index, facing, along, origin, length, height, area, "
         "bounds, reveal (the side of an opening: no skirting, crown or corners), openings [{kind door|window, uMin, "
         "uMax, yMin, yMax, width, height}] (u runs along the wall to the right seen from the front, from `origin`; "
         "y is the height above origin.y, the span's lowest point), surfaces}] (a span is a straight run of wall: "
         "coplanar wall "
         "pieces of several brushes are one), regions [{index, role, area, normal, bounds, surfaces}] (floors, "
         "ceilings, treads, ground), corners [{kind inner|outer, base, height, spans}], trims [{kind skirting|crown|"
         "outerCorner|openingFrame, start, end, length, facing, span, otherSpan?, opening?}] (strips along the floor "
         "joints and ceiling joints of walls, on outer vertical corners and around openings: a derived list, the "
         "document gets no trim brushes; the sides of an opening get frame strips only, a window also a sill strip), "
         "texelsPerMetre (the level's one density: the document's `texelsPerMetre`, "
         "or the argument of that name when the document keeps the default 128), densityIssues [{slot, slotIndex, "
         "texelsU, texelsV, wanted, suggestedScale, suggestedMetresPerTile, message, hint}] (slots whose texture, "
         "metresPerTile and scale give a different density; slots without an image are skipped), notes}. Each list "
         "has its count (brushCount, surfaceCount, wallSpanCount, ...) and shows at most 2000 entries. `brushes` "
         "limits "
         "`brushes` and `surfaces` to those ids (the spans, regions and trims always cover the whole level). "
         "ROLES: floor (faces up, slope at most slopeLimitDeg), ceiling (faces down), wall (steeper, also the sides "
         "of a doorway), riser (a wall up to stepMaxHeight high between two floors, or a stairs brush's riser<i>), "
         "tread (a floor at the top of a riser, or tread<i>), ground (a floor with nothing above its middle: the "
         "outside), trim (every surface of a brush tagged \"trim\"). A door is a notch in a wall span that starts at "
         "the floor; a window is a closed hole. A doorway that reaches the ceiling splits the wall into two spans "
         "instead. Errors name the argument with its JSON pointer; a level that does not fold (a brush that fails the "
         "boolean) is `failed` and names the brush. Docs: docs/modeling/MODELING_LEVELS.md, \"Surface roles\".",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"The level document, a project path ending in .level.json, e.g. \"levels/hall.level.json\"."},
               "brushes":{"type":"array","items":{"type":"string"},"description":"Only report these brush ids (default: every brush). The analysis always covers the whole level."},
               "slopeLimitDeg":{"type":"number","minimum":0,"maximum":89,"default":45,"description":"The steepest slope that still counts as floor, in degrees; steeper is wall. The default is the CharacterController3D slope limit."},
               "stepMaxHeight":{"type":"number","minimum":0,"maximum":2,"default":0.5,"description":"The tallest riser in metres: a low wall between two floors up to this height is a step."},
               "texelsPerMetre":{"type":"number","minimum":0,"maximum":8192,"description":"The project's style-guide texel density, used only when the document keeps the default 128 (0 or left out: the default)."}}})"),
         true, "scene"},
        [](const Json& a) { return cmd_roles(a); });

    declare_command_capabilities(I.commands, {{"level.roles", capability_sets::reads()}});
}

}  // namespace fa
