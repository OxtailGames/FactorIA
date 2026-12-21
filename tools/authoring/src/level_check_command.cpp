// level.check (M113, package 4c, docs/modeling/MODELING_LEVELS.md, "Checking a level"): leaks, slivers and reach of a level document, read-only.
// The measuring is engine/scene/include/fa/scene/level_check.h; this file reads the arguments and the document and shapes the answer.
// project.validate does not run it: it measures the folded solid, which takes seconds on a big level.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/level_check.h"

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
            std::format("Pass a number from {} to {}, e.g. {}.", lo, hi, dflt > lo && dflt <= hi ? dflt : hi * 0.25));
    const double v = a[key].get<double>();
    if (!(v >= lo && v <= hi))
        bad(pointer, std::format("is {}, outside {} to {}.", v, lo, hi),
            std::format("Pass a number from {} to {}.", lo, hi));
    return v;
}

Json finding_json(const LevelFinding& f) {
    Json j = Json::object({{"kind", level_check_kind_name(f.kind)},
                           {"severity", f.severity},
                           {"message", f.message},
                           {"hint", f.hint},
                           {"brushes", Json::array()},
                           {"position", vec3(f.position)},
                           {"bounds", bounds_json(f.bmin, f.bmax)},
                           {"measure", r3(f.measure)},
                           {"count", f.count}});
    for (const std::string& b : f.brushes) j["brushes"].push_back(b);
    return j;
}

Json cmd_check(const Json& a) {
    const std::string path = level_path(a);
    if (!fs::exists(path))
        throw CommandError("not_found", "Level document '" + path + "' does not exist.",
                           "Level documents are *.level.json files; list the project's with fs.list.");
    auto loaded = load_level_doc(path);
    if (!loaded.ok())
        throw CommandError("invalid_argument", loaded.error().message,
                           loaded.error().hint.empty() ? "Fix the file." : loaded.error().hint);
    const LevelDoc& doc = loaded.value();
    const LevelGuides g = doc.guides.value_or(LevelGuides{});

    LevelCheckOptions o;
    o.height = float(number_arg(a, "height", 0.01, 100.0, double(g.height.value_or(kLevelDefaultCharacterHeight))));
    o.radius = float(number_arg(a, "radius", 0.01, 50.0, double(g.radius.value_or(kLevelDefaultCharacterRadius))));
    o.stepHeight =
        float(number_arg(a, "stepHeight", 0.01, 50.0, double(g.stepHeight.value_or(kLevelDefaultCharacterStepHeight))));
    o.slopeLimit =
        float(number_arg(a, "slopeLimit", 0.1, 89.0, double(g.slopeLimit.value_or(kLevelDefaultCharacterSlopeLimit))));
    o.jumpHeight = float(number_arg(a, "jumpHeight", 0.0, 20.0, double(g.jumpHeight)));
    o.reach = float(number_arg(a, "reach", 0.0, 100.0, double(g.reach)));
    o.voxelSize = float(number_arg(a, "voxelSize", 0.0, 4.0, 0.0));
    if (o.voxelSize != 0.0f && o.voxelSize < 0.01f)
        bad("/voxelSize", "is " + std::to_string(o.voxelSize) + ", under 0.01.",
            "Pass 0 (or leave it out) to let the check choose, or a size from 0.01 to 4 metres.");
    o.minThickness = float(number_arg(a, "minThickness", 0.001, 0.5, 0.05));
    if (a.contains("start") && !a["start"].is_null()) {
        const Json& s = a["start"];
        if (!s.is_array() || s.size() != 3)
            bad("/start", "must be [x, y, z] in level space, got " + describe_json_value(s) + ".",
                "Pass the point on the floor the character starts at, e.g. [0, 0, 0].");
        double v[3];
        for (std::size_t i = 0; i < 3; ++i) {
            if (!s[i].is_number() || !std::isfinite(s[i].get<double>()) || std::fabs(s[i].get<double>()) > 1.0e6)
                bad("/start/" + std::to_string(i),
                    "must be a finite number up to 1000000, got " + describe_json_value(s[i]) + ".",
                    "Pass [x, y, z] in metres.");
            v[i] = s[i].get<double>();
        }
        o.start = Vec3{float(v[0]), float(v[1]), float(v[2])};
    }
    if (a.contains("kinds") && !a["kinds"].is_null()) {
        if (!a["kinds"].is_array())
            bad("/kinds", "must be a list of check groups, got " + describe_json_value(a["kinds"]) + ".",
                "Pass a subset of [\"leaks\", \"slivers\", \"reach\"].");
        const std::vector<std::string> groups = level_check_group_names();
        o.leaks = o.slivers = o.reach_ = false;
        std::size_t i = 0;
        for (const Json& v : a["kinds"]) {
            const std::string pointer = "/kinds/" + std::to_string(i++);
            const std::string name = v.is_string() ? v.get<std::string>() : std::string();
            if (name == "leaks")
                o.leaks = true;
            else if (name == "slivers")
                o.slivers = true;
            else if (name == "reach")
                o.reach_ = true;
            else
                bad(pointer,
                    v.is_string() ? "'" + name + "' is not a check group."
                                  : "must be text, got " + describe_json_value(v) + ".",
                    "Groups: " + (v.is_string() ? did_you_mean(name, groups) : join(groups, ", ")) + ".");
        }
        if (!o.leaks && !o.slivers && !o.reach_)
            bad("/kinds", "is empty: nothing would be checked.",
                "Pass at least one of [\"leaks\", \"slivers\", \"reach\"], or leave it out for all.");
    }

    auto checked = level_check(doc, o);
    if (!checked.ok())
        throw CommandError("failed", path + ": " + checked.error().message,
                           checked.error().hint.empty() ? "Check a smaller level." : checked.error().hint);
    const LevelCheckReport& rep = checked.value();

    Json out = Json::object({{"path", path}, {"ok", rep.ok()}});
    out["settings"] = Json::object({{"height", r3(o.height)},
                                    {"radius", r3(o.radius)},
                                    {"stepHeight", r3(o.stepHeight)},
                                    {"slopeLimit", r3(o.slopeLimit)},
                                    {"jumpHeight", r3(o.jumpHeight)},
                                    {"reach", r3(o.reach)},
                                    {"minThickness", r3(o.minThickness)},
                                    {"voxelSize", r3(rep.voxelSize)}});
    out["errorCount"] = rep.errors;
    out["warningCount"] = rep.warnings;
    out["infoCount"] = rep.infos;
    Json byKind = Json::object();
    std::vector<std::size_t> counts(std::size_t(LevelCheckKind::Skipped) + 1, 0);
    Capped findings;
    for (const LevelFinding& f : rep.findings) {
        ++counts[std::size_t(f.kind)];
        findings.add(finding_json(f));
    }
    for (std::size_t k = 0; k < counts.size(); ++k)
        if (counts[k]) byKind[level_check_kind_name(LevelCheckKind(k))] = counts[k];
    out["countByKind"] = byKind;
    out["findings"] = findings.list;
    out["findingCount"] = findings.count;
    out["triangles"] = rep.triangles;
    out["columns"] = rep.columns;
    out["voxels"] = rep.voxels;
    if (o.reach_) {
        out["standingPlaces"] = rep.standingPlaces;
        out["reachablePlaces"] = rep.reachablePlaces;
        out["start"] = rep.start ? vec3(*rep.start) : Json(nullptr);
    }
    return out;
}

}  // namespace

void register_level_check_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"level.check",
         "Check a level document for leaks, slivers and unreachable or too tight places before anyone plays it.",
         "Folds the brushes of a *.level.json in memory (nothing is written) and measures the solid with the "
         "character's body: guides.height / radius / stepHeight / slopeLimit (default 1.8, 0.4, 0.3, 45) and "
         "guides.jumpHeight / reach, each overridable by an argument. Groups (`kinds`): leaks, slivers, reach. Not "
         "part "
         "of project.validate: run it yourself. Example: level.check {\"path\":\"levels/hall.level.json\","
         "\"start\":[0,0,0]}" FA_COMMAND_DETAILS
         "GROUPS: `leaks` (a closed room joined to the outside by a gap narrower than the body: an error with the "
         "gap's position, width and the brushes to overlap; a doorway or window as wide as the body is an entrance, "
         "not a leak), `slivers` (degenerateFace, thinWall: solid thinner than minThickness, thinGap: a crack between "
         "two faces) and `reach` (from the start: the `start` argument, else the centre of a brush tagged spawn or "
         "start, else the largest floor at the lowest height; unreachable floor areas of at least 1 square metre, "
         "tooTight passages the "
         "character does not fit through but a body half as wide and 60 percent as tall does, and startNotOnFloor). A "
         "room needs a floor brush: the floor is part of the room. "
         "Result: {path, ok (no error findings), settings {height, radius, stepHeight, slopeLimit, jumpHeight, reach, "
         "minThickness, voxelSize (the grid cell used: the argument, or radius / 2 raised when the level is big)}, "
         "errorCount, warningCount, infoCount, countByKind {kind: count}, findings [{kind leak|degenerateFace|thinWall|"
         "thinGap|unreachable|tooTight|startNotOnFloor|skipped, severity error|warning|info, message (what and where), "
         "hint (how to fix it), brushes (ids nearest to it, at most 3), position [x, y, z], bounds {min, max}, measure "
         "(metres: a gap or wall width, a headroom; square metres for unreachable; square millimetres for "
         "degenerateFace), count}], findingCount, triangles, columns, voxels, standingPlaces, reachablePlaces, start "
         "(reach only)}. `findings` lists at most 2000 entries, errors first; findingCount counts all. A `skipped` "
         "finding says a test did not run in full (a limit was reached) and what to change. Only the first leak of "
         "each "
         "room is reported; gaps thinner than voxelSize are found by `slivers`, not `leaks`. It is not part of "
         "project.validate (it takes seconds on a big level): run it yourself. Errors name the argument with its JSON "
         "pointer; a level that does not fold is `failed` and names the brush; a level too big for the grid says which "
         "voxelSize to use. Docs: docs/modeling/MODELING_LEVELS.md, \"Checking a level\".",
         parse_schema(R"({"type":"object","additionalProperties":false,"required":["path"],"properties":{
               "path":{"type":"string","x-fa-path":"read","description":"The level document, a project path ending in .level.json, e.g. \"levels/hall.level.json\"."},
               "start":{"type":"array","items":{"type":"number"},"minItems":3,"maxItems":3,"description":"Where the character starts, [x, y, z] in level space (default: the centre of a brush tagged spawn or start, else the largest floor that fits at the lowest height). The nearest floor within 1 m is used."},
               "height":{"type":"number","minimum":0.01,"maximum":100,"description":"The character's height in metres (default: guides.height, else 1.8)."},
               "radius":{"type":"number","minimum":0.01,"maximum":50,"description":"The character's capsule radius in metres (default: guides.radius, else 0.4)."},
               "stepHeight":{"type":"number","minimum":0.01,"maximum":50,"description":"The highest step it walks up, metres (default: guides.stepHeight, else 0.3)."},
               "slopeLimit":{"type":"number","minimum":0.1,"maximum":89,"description":"The steepest slope it walks up, degrees (default: guides.slopeLimit, else 45)."},
               "jumpHeight":{"type":"number","minimum":0,"maximum":20,"description":"The highest ledge it jumps onto, metres (default: guides.jumpHeight, 1.2)."},
               "reach":{"type":"number","minimum":0,"maximum":100,"description":"The widest gap it jumps across, metres (default: guides.reach, 4)."},
               "voxelSize":{"type":"number","minimum":0,"maximum":4,"description":"The grid cell in metres, 0.01 to 4 (default: radius / 2, raised when the level is too big for the grid limits). Smaller finds narrower gaps and costs memory and time."},
               "minThickness":{"type":"number","minimum":0.001,"maximum":0.5,"default":0.05,"description":"Solid thinner than this, or a gap narrower, is a sliver, in metres."},
               "kinds":{"type":"array","items":{"type":"string","enum":["leaks","slivers","reach"]},"description":"The groups to run (default: all three)."}}})"),
         true, "scene"},
        [](const Json& a) { return cmd_check(a); });

    declare_command_capabilities(I.commands, {{"level.check", capability_sets::reads()}});
}

}  // namespace fa
