// anim3d.motion_db and anim3d.motion_db_info: the motion database of motion matching (docs/animation/ANIMATION_3D_MOTION.md, "Motion database").
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "assets_anim3d_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr std::size_t kMaxClips = 1000;
constexpr std::size_t kMaxTags = 32;
constexpr std::size_t kMaxTagBytes = 64;
// The previous database is carried in `undo` only up to this size; a larger one is rebuilt by calling the command again.
constexpr std::size_t kMaxUndoBytes = 4u << 20;

Json hole_json(const MotionDbHole& h) {
    Json j = obj({{"kind", h.kind}, {"speed", round_to(h.speed, 3)}, {"turn", round_to(h.turn, 3)}});
    if (h.generateCall.is_object()) {
        j["generate"] = h.generateCall;
    } else {
        j["note"] = h.note;
    }
    return j;
}

// The steps the holes ask for: the ready generate calls, then what no generator makes.
void hole_steps(const std::vector<MotionDbHole>& holes, const std::string& dbPath, Json& steps) {
    if (holes.empty()) {
        steps.push_back("The database covers every standard speed and turn: no holes.");
        return;
    }
    std::size_t calls = 0;
    for (const MotionDbHole& h : holes) {
        if (h.generateCall.is_object()) {
            ++calls;
            steps.push_back(std::format("Hole: {} at {:g} m/s, turn {:g} deg/s: anim3d.generate {}", h.kind, h.speed,
                                        h.turn, h.generateCall.dump()));
        } else {
            steps.push_back("Hole: " + h.kind + ": " + h.note);
        }
    }
    if (calls > 0)
        steps.push_back("Run the generate calls above, then anim3d.motion_db again with their clips added to `clips` "
                        "(and overwrite true) to fill the holes; " +
                        dbPath + " is rebuilt from the recipe by assets.regenerate when a clip changes.");
}

// Reads the database at `rel`, a CommandError that names the file when it is missing or damaged.
MotionDb read_db(const std::string& projectDir, const std::string& rel) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) fail("not_found", "'" + rel + "' does not exist.", "anim3d.motion_db {clips, rig} writes one.");
    auto json = parse_json(*text, rel);
    if (!json.ok())
        fail("invalid_document", json.error().message,
             json.error().hint.empty() ? "Build the file again with anim3d.motion_db." : json.error().hint);
    auto db = motion_db_from_json(*json, rel);
    if (!db.ok()) fail("invalid_document", db.error().message, db.error().hint);
    return std::move(*db);
}

Json anim3d_motion_db_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("anim3d.motion_db", a, "", {"clips", "rig", "out", "mirror", "tags", "fps", "overwrite"});
    // `out` is judged before the rig and the clips are opened, so a path the project does not allow is refused first
    const bool hasOut = a.contains("out") && !a["out"].is_null();
    std::string out;
    if (hasOut) {
        out = motion_db_path_arg("anim3d.motion_db", a, "out");
        check_can_write("anim3d.motion_db", projectDir, out, tooling_detail::arg_bool(a, "overwrite", false));
    }
    const RigHold rig = rig_from_args("anim3d.motion_db", projectDir, a);
    if (!a.contains("clips") || !a["clips"].is_array() || a["clips"].empty())
        fail("invalid_argument", "anim3d.motion_db: give `clips`, a list of the 3D clips to make the database from.",
             "Example: {\"clips\":[\"anim/hero_walk.anim.json\",\"anim/hero_run.anim.json\"],"
             "\"rig\":\"assets/models/hero.rig.glb\"}. anim3d.info {} lists the clips.");
    if (a["clips"].size() > kMaxClips)
        fail("invalid_argument",
             std::format("anim3d.motion_db: `clips` has {} entries; a database takes at most {}.", a["clips"].size(),
                         kMaxClips),
             "Build several databases, one per kind of character motion.");
    std::vector<std::string> clipPaths;
    for (std::size_t i = 0; i < a["clips"].size(); ++i) {
        const Json& c = a["clips"][i];
        const std::string at = "/clips/" + std::to_string(i);
        if (!c.is_string())
            fail("invalid_argument", "anim3d.motion_db: " + at + " is " + describe_json_value(c) + ", not a clip path.",
                 "Each is a project-relative .anim.json path.");
        Json one = obj({{"c", c}});
        const std::string rel = clip_path_arg("anim3d.motion_db", one, "c");
        // case-insensitively: two spellings are one file on Windows and macOS
        const auto same = std::find_if(clipPaths.begin(), clipPaths.end(),
                                       [&](const std::string& o) { return to_lower(o) == to_lower(rel); });
        if (same != clipPaths.end())
            fail("invalid_argument",
                 *same == rel ? "anim3d.motion_db: " + at + " repeats the clip '" + rel + "'."
                              : "anim3d.motion_db: " + at + " is '" + rel + "', the same file as '" + *same +
                                    "' (the spelling differs only by case).",
                 "Name every clip once, with one spelling.");
        clipPaths.push_back(rel);
    }
    if (!hasOut) {
        out = "anim/" + stem_of(rig.path) + kMotionDbSuffix;
        check_can_write("anim3d.motion_db", projectDir, out, tooling_detail::arg_bool(a, "overwrite", false));
    }

    MotionDbOptions options;
    options.mirror = tooling_detail::arg_bool(a, "mirror", true);
    options.rate = float(number_arg("anim3d.motion_db", a, "fps", double(kMotionDbRate), 5.0, 120.0,
                                    "Rows per second of clip; 30 is what the format is made for."));
    if (a.contains("tags") && !a["tags"].is_null()) {
        if (!a["tags"].is_array() || a["tags"].size() > kMaxTags)
            fail("invalid_argument",
                 "anim3d.motion_db: `tags` must be a list of at most " + std::to_string(kMaxTags) + " strings, got " +
                     describe_json_value(a["tags"]) + ".",
                 "Example: [\"locomotion\"]. Every row of the database gets them.");
        for (std::size_t i = 0; i < a["tags"].size(); ++i) {
            if (!a["tags"][i].is_string() || a["tags"][i].get<std::string>().empty() ||
                a["tags"][i].get<std::string>().size() > kMaxTagBytes)
                fail("invalid_argument",
                     "anim3d.motion_db: /tags/" + std::to_string(i) + " must be a text of 1 to " +
                         std::to_string(kMaxTagBytes) + " characters.",
                     "Example: \"locomotion\".");
            options.tags.push_back(a["tags"][i].get<std::string>());
        }
    }

    std::vector<MotionDbSource> sources;
    for (const std::string& rel : clipPaths) sources.push_back({rel, read_clip(projectDir, rel)});
    auto built = build_motion_db(*rig.skeleton, sources, options);
    if (!built.ok()) fail("invalid_argument", "anim3d.motion_db: " + built.error().message, built.error().hint);
    MotionDb db = std::move(*built);
    db.rig = rig.path;
    const Json json = motion_db_to_json(db);
    if (auto back = motion_db_from_json(json, out); !back.ok())  // what was made reads back
        fail("failed", "anim3d.motion_db: " + back.error().message, back.error().hint);

    // The file the call replaces, for the undo; a very large one is not carried (the same call makes it again).
    Json before = nullptr;
    bool undoable = true;
    if (auto old = tooling_detail::read_file(project_file(projectDir, out))) {
        if (old->size() > kMaxUndoBytes)
            undoable = false;
        else
            before = clip_before(projectDir, out);
    }
    std::vector<std::string> inputs{rig.path};
    inputs.insert(inputs.end(), clipPaths.begin(), clipPaths.end());
    Json recipeClips = Json::array();
    for (const std::string& c : clipPaths) recipeClips.push_back(c);
    const Json recorded = made_clip_provenance(
        projectDir, "anim3d.motion_db",
        recipe_args(a, {{"clips", recipeClips},
                        {"rig", rig.path},
                        {"out", out},
                        {"mirror", options.mirror},
                        {"tags", string_list(options.tags)},
                        {"fps", round_to(options.rate, 3)}}),
        inputs, "Motion database of " + std::to_string(clipPaths.size()) + " clips on " + rig.path + ".");
    const Json prevProv = write_clip_json(projectDir, out, json, recorded, false, &motion_db_format());

    const std::vector<MotionDbHole> holes = find_motion_db_holes(db);
    Json clipList = Json::array();
    std::vector<std::size_t> rows(db.clips.size(), 0);
    for (const MotionDbEntry& e : db.entries) ++rows[e.clip];
    for (std::size_t i = 0; i < db.clips.size(); ++i)
        clipList.push_back(obj({{"path", db.clips[i].path},
                                {"duration", round_to(db.clips[i].duration, 4)},
                                {"loop", db.clips[i].loop},
                                {"rows", rows[i]}}));
    Json holeList = Json::array();
    for (const MotionDbHole& h : holes) holeList.push_back(hole_json(h));
    Json r = obj({{"path", out},
                  {"rig", rig.path},
                  {"rate", round_to(db.rate, 3)},
                  {"mirror", options.mirror},
                  {"rows", db.entries.size()},
                  {"clips", clipList},
                  {"holes", holeList}});
    if (undoable)
        r["undo"] = undo_restore(out, before, prevProv);
    else
        r["warnings"] =
            Json::array({"The database this call replaced is larger than " + std::to_string(kMaxUndoBytes >> 20) +
                         " MB, so `undo` is not returned: the same call with the old `clips` makes it again."});
    Json steps = Json::array();
    hole_steps(holes, out, steps);
    steps.push_back("anim3d.motion_db_info {\"path\":\"" + out +
                    "\"} reports the holes again and whether a clip changed since (a stale database); project.validate "
                    "warns about it too.");
    r["nextSteps"] = steps;
    return r;
}

Json anim3d_motion_db_info_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("anim3d.motion_db_info", a, "", {"path"});
    if (!a.contains("path") || a["path"].is_null()) {
        Json files = Json::array();
        ProjectRootGuard root(projectDir);
        for (const std::string& f : fs::list(".", true, ".json")) {
            if (!ends_with(to_lower(f), kMotionDbSuffix)) continue;
            // not what the other listings of project files skip: hidden folders, node_modules and the top-level build/
            const std::vector<std::string> parts = split(f, '/');
            bool skip = false;
            for (std::size_t i = 0; i + 1 < parts.size(); ++i)
                if ((!parts[i].empty() && parts[i][0] == '.') || parts[i] == "node_modules" ||
                    (i == 0 && parts[i] == "build"))
                    skip = true;
            if (!skip) files.push_back(f);
        }
        Json r = obj({{"databases", files}});
        r["nextSteps"] = Json::array(
            {files.empty()
                 ? "No motion databases yet: anim3d.motion_db {clips, rig} writes one."
                 : "anim3d.motion_db_info {\"path\": <one of these>} lists its clips, holes and whether it is stale."});
        return r;
    }
    const std::string rel = motion_db_path_arg("anim3d.motion_db_info", a, "path");
    const MotionDb db = read_db(projectDir, rel);
    Json clipList = Json::array();
    std::vector<std::size_t> rows(db.clips.size(), 0);
    for (const MotionDbEntry& e : db.entries) ++rows[e.clip];
    bool stale = false;
    for (std::size_t i = 0; i < db.clips.size(); ++i) {
        const MotionDbClip& c = db.clips[i];
        std::string state = "current";
        auto text = tooling_detail::read_file(project_file(projectDir, c.path));
        if (!text) {
            state = "missing";
        } else if (auto json = parse_json(*text, c.path); !json.ok() || !is_anim3d_json(*json)) {
            state = "unreadable";
        } else if (auto clip = parse_anim3d(*json, c.path); !clip.ok()) {
            state = "unreadable";
        } else if (anim3d_content_hash(**clip) != c.hash) {
            state = "changed";
        }
        if (state != "current") stale = true;
        clipList.push_back(obj({{"path", c.path},
                                {"duration", round_to(c.duration, 4)},
                                {"loop", c.loop},
                                {"rows", rows[i]},
                                {"state", state}}));
    }
    Json holeList = Json::array();
    const std::vector<MotionDbHole> holes = find_motion_db_holes(db);
    for (const MotionDbHole& h : holes) holeList.push_back(hole_json(h));
    Json scale = Json::array();
    for (float s : db.scale) scale.push_back(round_to(s, 4));
    Json r = obj({{"path", rel},
                  {"rig", db.rig},
                  {"rate", round_to(db.rate, 3)},
                  {"rows", db.entries.size()},
                  {"stale", stale},
                  {"clips", clipList},
                  {"scale", scale},
                  {"holes", holeList}});
    Json steps = Json::array();
    if (stale)
        steps.push_back("A clip changed or is gone since the database was built: anim3d.motion_db with the same "
                        "`clips` and overwrite true builds it again (assets.regenerate does it from the recipe).");
    hole_steps(holes, rel, steps);
    r["nextSteps"] = steps;
    return r;
}

}  // namespace

void register_anim3d_motion_db_commands(CommandRegistry& registry, const std::string& projectDir) {
    const std::string kUndoNote =
        " The result carries `undo`: {command: \"anim3d.restore\", args} puts the previous database file back (or "
        "deletes a file this call created), which is how the editor undoes it.";
    const Json rigProp = path_property(
        "read",
        "The baked rig the clips were made for: a .rig.glb written by rig.bake, or the .rig.json that bakes it. "
        "Project-relative.");
    {
        CommandInfo info;
        info.name = "anim3d.motion_db";
        info.category = "anim";
        info.readOnly = false;  // it writes the database file and its record in assets.json
        info.summary = "Build the motion database of a set of 3D clips (one row of 27 features per frame, mirrored "
                       "copies too) and list the speeds and turns it has no clip for.";
        info.description =
            "Samples every clip at `fps` (30) and writes `*.motiondb.json` (format factoria.motiondb/1): for each "
            "frame the character's future path at 0.2, 0.4 and 0.6 s, the feet (position and velocity) and the hip "
            "velocity, all in the root's own space, plus `scale`, the spread of every dimension. `mirror` (default "
            "true) adds every frame mirrored left to right. Result: `rows`, `clips`, and `holes`: the standard speeds "
            "and in-place turns with no rows, each with the ready `generate` arguments for anim3d.generate. Refuses "
            "to replace a file unless `overwrite`. Deterministic. Details and example: "
            "docs/animation/ANIMATION_3D_MOTION.md, "
            "\"Motion database\"." FA_COMMAND_DETAILS
            "A clip that stays in place but names a groundSpeed (every generated walk and run) travels at that "
            "speed; a clip whose root moves keeps its own motion. Mirroring assumes a symmetric rig, as rig.bake "
            "makes. Every row is tagged with the clip's generator kind, its file name, loop or once, and `tags`. "
            "Each clip's content hash is recorded, so anim3d.motion_db_info and project.validate say when a clip "
            "changed after the database was built. Holes: speeds 0, 1.4, 3 and 5 m/s, in-place turns of +-45, +-90 "
            "and +-180 deg, plus start and stop transitions, which no generator makes (`note` says what to do). The "
            "recipe is recorded, so assets.regenerate makes it again. Example: "
            "{\"clips\":[\"anim/hero_walk.anim.json\","
            "\"anim/hero_run.anim.json\"],\"rig\":\"assets/models/hero.rig.glb\"}" +
            kUndoNote;
        Json clipsProp =
            Json::object({{"type", "array"},
                          {"items", path_property("read", "A 3D clip (ending in .anim.json), project-relative.")},
                          {"minItems", 1},
                          {"maxItems", int(kMaxClips)},
                          {"description", "The 3D clips the database is made from, each once."}});
        Json tagsProp = Json::object({{"type", "array"},
                                      {"items", Json::object({{"type", "string"}})},
                                      {"maxItems", int(kMaxTags)},
                                      {"description", "Tags added to every row (the matcher can filter by tag)."}});
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"clips", "rig"})},
             {"properties",
              obj({{"clips", clipsProp},
                   {"rig", rigProp},
                   {"out", path_property("write", "Where to write the database (ending in .motiondb.json; default "
                                                  "anim/<rig name>.motiondb.json).")},
                   {"mirror", bool_prop("Add every frame mirrored left to right too (default true).")},
                   {"tags", tagsProp},
                   {"fps", num_prop("Rows per second of clip (default 30, the rate the format is made for).", 5, 120)},
                   {"overwrite", bool_prop("Replace the database at `out` if it exists.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_motion_db_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "anim3d.motion_db_info";
        info.category = "anim";
        info.readOnly = true;
        info.summary = "List the motion databases of the project, or one's clips, holes and whether a clip changed "
                       "since it was built.";
        info.description =
            "Without `path`: the *.motiondb.json files. With it: the rig, the rate, the rows, each clip with its "
            "`state` (current, changed, missing or unreadable: the content hash recorded at build time against the "
            "clip file now; `stale` is true when any is not current), `scale` and the `holes` as anim3d.motion_db "
            "reports them. Nothing is written. Example: {\"path\":\"anim/hero.motiondb.json\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              obj({{"path", path_property("read", "The motion database (ending in .motiondb.json), project-relative; "
                                                  "omit it to list them.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_motion_db_info_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry,
                                 {{"anim3d.motion_db", writes_project()}, {"anim3d.motion_db_info", reads()}});
}

}  // namespace fa::assets_detail
