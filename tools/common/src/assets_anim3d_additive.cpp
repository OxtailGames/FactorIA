// The anim3d.* commands about additive clips: anim3d.make_additive (a clip turned into its differences from a reference)
// and anim3d.aim_offset (the additive poses of an aim offset and the graph layer that blends them). The maths is in
// fa/scene/anim3d_additive.h. Docs: docs/animation/ANIMATION_3D_LAYERS.md.
#include <algorithm>
#include <cmath>
#include <format>

#include "assets_anim3d_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/skeleton.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kMakeName = "anim3d.make_additive";
constexpr const char* kAimName = "anim3d.aim_offset";

// ------------------------------------------------------------------------------------------------------ make_additive --

// `reference`: "first" (default), "rest" or {clip, time}.
struct Reference {
    Json form = "first";
    std::string path;  // of the reference clip, "" for "first" and "rest"
    std::shared_ptr<const Anim3DClip> clip;
    double time = 0;
};

Reference reference_arg(const std::string& projectDir, const Json& a) {
    const char* hint = "Example: \"reference\": \"first\" (the clip's first frame), \"rest\" (the bind pose) or "
                       "{\"clip\": \"anim/hero_idle.anim.json\", \"time\": 0}.";
    Reference out;
    if (!a.contains("reference") || a["reference"].is_null()) return out;
    const Json& r = a["reference"];
    if (r.is_string() && (r == "first" || r == "rest")) {
        out.form = r;
        return out;
    }
    if (r.is_string()) {
        const std::string said = r.get<std::string>();
        const std::string meant = did_you_mean(said, std::vector<std::string>{"first", "rest"});
        fail("invalid_argument", std::string(kMakeName) + ": /reference: unknown reference '" + said + "'.",
             meant.empty() ? std::string(hint) : meant + " " + hint);
    }
    if (!r.is_object())
        fail("invalid_argument",
             std::string(kMakeName) + ": /reference must be a text or an object, got " + describe_json_value(r) + ".",
             hint);
    check_arg_keys(kMakeName, r, "/reference", {"clip", "time"});
    out.path = clip_path_arg(kMakeName, r, "clip");
    out.clip = read_clip(projectDir, out.path);
    if (out.clip->is_additive())
        fail("invalid_argument",
             std::string(kMakeName) + ": /reference/clip '" + out.path + "' is additive: its keys are not a pose.",
             "Give an ordinary clip as the reference, e.g. the idle the layer will play over.");
    out.time = number_arg(kMakeName, r, "time", 0.0, 0.0, double(out.clip->duration),
                          "Seconds into the reference clip, from 0 to its duration.");
    out.form = Json::object({{"clip", out.path}, {"time", round_to(out.time, 5)}});
    return out;
}

Pose pose_at(const std::string& rel, const Anim3DClip& clip, const Rig3D& rig, double time) {
    if (const std::vector<ClipIssue> issues = check_anim3d_rig(clip, rig); !issues.empty())
        fail("invalid_argument",
             std::string(kMakeName) + ": " + rel + " " + issues[0].pointer + ": " + issues[0].message + ".",
             issues[0].hint);
    Pose pose = rig.rest;
    sample_anim3d(clip, bind_anim3d(clip, *rig.skeleton), *rig.skeleton, float(time), pose);
    return pose;
}

Json make_additive_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(
        kMakeName, a, "",
        {"clip", "reference", "out", "rig", "tolerance", "translationTolerance", "fps", "dryRun", "overwrite"});
    const std::string rel = clip_path_arg(kMakeName, a, "clip");
    const auto clip = read_clip(projectDir, rel);
    if (clip->is_additive())
        fail("invalid_argument", std::string(kMakeName) + ": '" + rel + "' is additive already.",
             "Layer it as it is, or give the clip it was made from (its `additive.source` names it).");
    const Reference ref = reference_arg(projectDir, a);

    AdditiveOptions options;
    options.fps = float(number_arg(kMakeName, a, "fps", 60.0, 1.0, 240.0, "Frames per second of the work grid."));
    options.tolerance = float(number_arg(kMakeName, a, "tolerance", 0.25, 0.0, 45.0,
                                         "Degrees a rotation may be off after the keys are reduced."));
    options.translationTolerance = float(number_arg(kMakeName, a, "translationTolerance", 0.001, 0.0, 10.0,
                                                    "Model units a translation may be off."));
    const std::string base = rel.substr(0, rel.size() - std::string_view(kClipSuffix).size());
    const std::string out =
        a.contains("out") && !a["out"].is_null() ? clip_path_arg(kMakeName, a, "out") : base + "_additive" + kClipSuffix;
    if (to_lower(out) == to_lower(rel) || (!ref.path.empty() && to_lower(out) == to_lower(ref.path)))
        fail("invalid_argument",
             std::string(kMakeName) + ": `out` is '" + out + "', the clip it is made from: the original is never changed.",
             "Give another `out`, or leave it out for " + base + "_additive" + kClipSuffix + ".");
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    check_can_write(kMakeName, projectDir, out, dryRun || tooling_detail::arg_bool(a, "overwrite", false));

    const RigHold rig = rig_for_clip(kMakeName, projectDir, a, *clip);
    Pose reference = rig.rig.rest;
    if (ref.clip)
        reference = pose_at(ref.path, *ref.clip, rig.rig, ref.time);
    else if (ref.form == "first")
        reference = pose_at(rel, *clip, rig.rig, 0.0);
    auto made = make_additive_anim3d(*clip, rig.rig, reference, options);
    if (!made.ok()) fail("invalid_argument", std::string(kMakeName) + ": " + made.error().message, made.error().hint);
    Anim3DClip result = std::move(made->clip);
    result.additive = Json::object({{"reference", ref.form}, {"source", rel}});
    result.rig = rig.path;
    result.doc = std::format("{} as differences from {}", stem_of(rel),
                             ref.clip                ? std::format("{} at {:g} s", stem_of(ref.path), ref.time)
                             : ref.form == "rest" ? std::string("the rest pose")
                                                  : std::string("its first frame"));
    const Json json = anim3d_to_json(result);
    parse_clip_or_fail(json, out);  // what was made reads back

    Json r = clip_summary(result);
    r["path"] = out;
    r["rig"] = rig.path;
    r["reference"] = ref.form;
    r["report"] = obj({{"bones", made->bones},
                       {"keys", made->keys},
                       {"maxRotationError", round_to(double(made->maxRotationError), 3)},
                       {"maxTranslationError", round_to(double(made->maxTranslationError), 5)},
                       {"maxScaleError", round_to(double(made->maxScaleError), 5)},
                       {"maxWeightError", round_to(double(made->maxWeightError), 5)}});
    r["notes"] = string_list(made->notes);
    if (dryRun) {
        r["dryRun"] = true;
        std::error_code ec;
        r["exists"] = stdfs::exists(project_file(projectDir, out), ec);
        return r;
    }
    std::vector<std::string> inputs{rel, rig.path};
    if (!ref.path.empty() && ref.path != rel) inputs.push_back(ref.path);
    const Json before = clip_before(projectDir, out);
    const Json recorded = made_clip_provenance(
        projectDir, kMakeName,
        recipe_args(a, {{"clip", rel}, {"reference", ref.form}, {"rig", rig.path}, {"out", out}}), inputs,
        "Additive clip made from " + rel + ".");
    const Json prevProv = write_clip_json(projectDir, out, json, recorded);
    r["undo"] = undo_restore(out, before, prevProv);
    const std::string name = stem_of(out);
    r["nextSteps"] = Json::array(
        {"Add \"" + name + "\": \"" + out +
             "\" to Animator.clips and play it on a layer: {\"name\": \"extra\", \"mode\": \"additive\", "
             "\"clip\": \"" +
             name + "\"} in Animator.layers or the graph's `layers`.",
         "anim3d.preview {\"path\": \"" + out + "\"} draws it over its reference."});
    return r;
}

// -------------------------------------------------------------------------------------------------------- aim_offset --

void range_arg(const Json& a, const char* key, float& lo, float& hi) {
    if (!a.contains(key) || a[key].is_null()) return;
    const std::string hint =
        std::format("Example: \"{}\": [-60, 60], or 60 for the same on both sides. Degrees.", key);
    const Json& v = a[key];
    auto number = [](const Json& j) { return float(std::clamp(j.get<double>(), -1000.0, 1000.0)); };
    if (v.is_number()) {
        hi = std::fabs(number(v));
        lo = -hi;
        return;
    }
    if (!v.is_array() || v.size() != 2 || !v[0].is_number() || !v[1].is_number())
        fail("invalid_argument",
             std::format("{}: /{} must be a number or [min, max], got {}.", kAimName, key, describe_json_value(v)),
             hint);
    lo = number(v[0]);
    hi = number(v[1]);
}

// An angle in a file and clip name: -90, 0, 22.5.
std::string angle_text(float degrees) { return std::format("{:g}", std::round(double(degrees) * 10.0) / 10.0 + 0.0); }

bool plain_name(const std::string& s) {
    return !s.empty() && s.size() <= 64 && std::all_of(s.begin(), s.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-';
    });
}

Json aim_offset_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kAimName, a, "",
                   {"rig", "model", "yaw", "pitch", "bones", "poses", "out", "layer", "params", "dryRun", "overwrite"});
    const bool hasRig = a.contains("rig") && !a["rig"].is_null(), hasModel = a.contains("model") && !a["model"].is_null();
    if (hasRig && hasModel)
        fail("invalid_argument", std::string(kAimName) + ": /model: give `rig` or `model`, not both.",
             "They name the same file: the baked .rig.glb (or the .rig.json that bakes it).");

    AimOffsetOptions options;
    range_arg(a, "yaw", options.yawMin, options.yawMax);
    range_arg(a, "pitch", options.pitchMin, options.pitchMax);
    if (a.contains("poses") && !a["poses"].is_null()) {
        const Json& p = a["poses"];
        if (!p.is_array() || p.size() != 2 || !p[0].is_number_integer() || !p[1].is_number_integer())
            fail("invalid_argument",
                 std::string(kAimName) + ": /poses must be [columns, rows], got " + describe_json_value(p) + ".",
                 "Example: \"poses\": [5, 3] (yaw by pitch) or [3, 3].");
        options.columns = int(std::clamp(p[0].get<double>(), -1.0, 1000.0));
        options.rows = int(std::clamp(p[1].get<double>(), -1.0, 1000.0));
    }
    if (a.contains("bones") && !a["bones"].is_null()) {
        const Json& b = a["bones"];
        if (!b.is_array() || b.empty() || b.size() > 256 ||
            !std::all_of(b.begin(), b.end(), [](const Json& j) { return j.is_string(); }))
            fail("invalid_argument", std::string(kAimName) + ": /bones must be a list of 1 to 256 bones or roles.",
                 "Example: \"bones\": [\"spine\", \"neck\", \"head\"].");
        options.bones.clear();
        for (const Json& j : b) options.bones.push_back(j.get<std::string>());
    }
    std::string layerName = "aim";
    if (a.contains("layer") && !a["layer"].is_null()) {
        if (!a["layer"].is_string() || !plain_name(a["layer"].get<std::string>()))
            fail("invalid_argument", std::string(kAimName) + ": /layer must be a name of letters, digits, _ and -.",
                 "Example: \"layer\": \"aim\". It names the layer and the pose clips.");
        layerName = a["layer"].get<std::string>();
    }
    std::string yawParam = "aimYaw", pitchParam = "aimPitch";
    if (a.contains("params") && !a["params"].is_null()) {
        const Json& p = a["params"];
        if (!p.is_array() || p.size() != 2 || !p[0].is_string() || !p[1].is_string() ||
            !plain_name(p[0].get<std::string>()) || !plain_name(p[1].get<std::string>()) || p[0] == p[1])
            fail("invalid_argument", std::string(kAimName) + ": /params must be two different parameter names.",
                 "Example: \"params\": [\"aimYaw\", \"aimPitch\"].");
        yawParam = p[0].get<std::string>();
        pitchParam = p[1].get<std::string>();
    }

    const RigHold rig = rig_from_args(kAimName, projectDir, a, hasModel ? "model" : "rig");
    const std::string graphRel = a.contains("out") && !a["out"].is_null()
                                     ? graph_path_arg(kAimName, a, "out")
                                     : "anim/" + stem_of(rig.path) + "_" + layerName + kGraphSuffix;
    auto made = make_aim_offset(rig.rig, options);
    if (!made.ok()) fail("invalid_argument", std::string(kAimName) + ": " + made.error().message, made.error().hint);

    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);

    // The pose clips, named beside the graph.
    std::string base = graphRel.substr(0, graphRel.size() - std::string_view(kGraphSuffix).size());
    if (!ends_with(to_lower(base), "_" + to_lower(layerName))) base += "_" + layerName;
    struct File {
        std::string name, path;
        float yaw, pitch;
        Json json;
    };
    std::vector<File> files;
    for (AimPose& pose : made->poses) {
        const std::string suffix = "_y" + angle_text(pose.yaw) + "_p" + angle_text(pose.pitch);
        File f{layerName + suffix, base + suffix + kClipSuffix, pose.yaw, pose.pitch, Json()};
        pose.clip.rig = rig.path;
        pose.clip.doc = std::format("aim pose: yaw {}, pitch {}", angle_text(pose.yaw), angle_text(pose.pitch));
        f.json = anim3d_to_json(pose.clip);
        parse_clip_or_fail(f.json, f.path);
        files.push_back(std::move(f));
    }

    // The graph: the layer goes into the one that is there, or into a new one.
    const Json graphOld = graph_before(kAimName, projectDir, graphRel);
    Json graph = graphOld.is_null() ? Json::object({{"format", kAnimGraphFormat}}) : graphOld;
    if (!graphOld.is_null())
        if (const std::string error = first_graph_error(graphOld); !error.empty())
            fail("invalid_document", std::string(kAimName) + ": '" + graphRel + "' has errors, " + error,
                 "Fix the graph first (project.validate shows them), or give another `out`.");
    if (!graph.contains("params")) graph["params"] = Json::object();
    for (const std::string& name : {yawParam, pitchParam}) {
        if (!graph["params"].contains(name))
            graph["params"][name] = 0;
        else if (!graph["params"][name].is_number())
            fail("invalid_argument",
                 std::string(kAimName) + ": " + graphRel + " /params/" + name + " is not a number.",
                 "The aim offset reads it as degrees: pick other names with `params`.");
    }
    Json points = Json::array();
    for (const File& f : files)
        points.push_back(Json::object({{"clip", f.name},
                                       {"at", Json::array({round_to(double(f.yaw), 4), round_to(double(f.pitch), 4)})}}));
    const Json blend = Json::object({{"type", "2d"},
                                     {"space", "grid"},
                                     {"x", yawParam},
                                     {"y", pitchParam},
                                     {"points", points}});
    Json layer = Json::object(
        {{"name", layerName}, {"mode", "additive"}, {"space", "model"}, {"blend", blend}, {"loop", true}});
    if (!graph.contains("layers") || !graph["layers"].is_array()) graph["layers"] = Json::array();
    bool placed = false;
    for (Json& l : graph["layers"]) {
        if (!l.is_object() || !l.contains("name") || l["name"] != layerName) continue;
        const bool same = l.contains("blend") && l["blend"] == blend && l.contains("mode") && l["mode"] == "additive" &&
                          l.contains("space") && l["space"] == "model";
        if (!same && !overwrite && !dryRun)
            fail("exists",
                 std::string(kAimName) + ": '" + graphRel + "' already has a layer '" + layerName + "' that differs.",
                 "Pass overwrite: true to replace its poses (weight, mask and speed are kept), or name another `layer`.");
        // What the user set on the layer stays; what makes it an aim offset is replaced.
        for (const char* key : {"clip", "states", "transitions", "state"}) l.erase(key);
        for (const char* key : {"mode", "space", "blend"}) l[key] = layer[key];
        layer = l;
        placed = true;
        break;
    }
    if (!placed) graph["layers"].push_back(layer);
    if (const std::string error = first_graph_error(graph); !error.empty())
        fail("invalid_argument", std::string(kAimName) + ": the graph would not be valid, " + error,
             "Give another `out`, or fix that part of the graph.");

    Json clips = Json::object();
    Json poses = Json::array();
    for (const File& f : files) {
        clips[f.name] = f.path;
        poses.push_back(Json::object({{"clip", f.name},
                                      {"path", f.path},
                                      {"yaw", round_to(double(f.yaw), 3)},
                                      {"pitch", round_to(double(f.pitch), 3)}}));
    }
    Json shares = Json::object();
    for (const auto& [bone, share] : made->shares) shares[bone] = round_to(double(share), 4);
    Json r = obj({{"path", graphRel}, {"rig", rig.path}, {"layer", layer}, {"poses", poses}, {"shares", shares}});
    r["notes"] = string_list(made->notes);
    r["animator"] = obj({{"model", rig.path}, {"graph", graphRel}, {"clips", clips}});
    if (dryRun) {
        r["dryRun"] = true;
        return r;
    }

    for (const File& f : files) check_can_write(kAimName, projectDir, f.path, overwrite);
    (void)project_write_file(projectDir, graphRel);
    Json recipe = Json::object({{"rig", rig.path},
                                {"yaw", Json::array({options.yawMin, options.yawMax})},
                                {"pitch", Json::array({options.pitchMin, options.pitchMax})},
                                {"poses", Json::array({options.columns, options.rows})},
                                {"bones", string_list(options.bones)},
                                {"out", graphRel},
                                {"layer", layerName},
                                {"params", Json::array({yawParam, pitchParam})}});
    Json undos = Json::array();
    Json written = Json::array();
    Json done = Json::array();  // what take_back() needs, should a later file fail
    try {
        for (const File& f : files) {
            const Json before = clip_before(projectDir, f.path);
            const Json recorded = made_clip_provenance(projectDir, kAimName, recipe, {rig.path},
                                                       "Aim pose made from " + rig.path + ".");
            done.push_back(obj({{"path", f.path}, {"before", before}}));
            const Json prevProv = write_clip_json(projectDir, f.path, f.json, recorded);
            done.back()["provenance"] = prevProv;
            undos.push_back(undo_restore(f.path, before, prevProv));
            written.push_back(f.path);
        }
        if (graphOld != graph) {
            write_graph_file(projectDir, graphRel, graph);
            undos.push_back(undo_restore(graphRel, graphOld, nullptr));
            written.push_back(graphRel);
        }
    } catch (const CommandError& error) {
        take_back(projectDir, done, error);
    }
    r["written"] = written;
    r["undos"] = undos;
    r["nextSteps"] = Json::array(
        {"Give the entity that shows " + rig.path + " the `animator` object as its Animator component (add its `clips` "
         "and `graph` to the one it has).",
         "From a script, self.entity.animator.aim(point, {yaw: [" + angle_text(options.yawMin) + ", " +
             angle_text(options.yawMax) + "], pitch: [" + angle_text(options.pitchMin) + ", " +
             angle_text(options.pitchMax) + "]}) turns it towards a point of the world."});
    return r;
}

}  // namespace

void register_anim3d_additive_commands(CommandRegistry& registry, const std::string& projectDir) {
    const std::string kUndoNote = " The result carries `undo`: {command: \"anim3d.restore\", args} puts a file back as "
                                  "it was (`undos` when there are several), which is how the editor undoes it.";
    {
        CommandInfo info;
        info.name = kMakeName;
        info.category = "anim";
        info.readOnly = false;
        info.summary = "Turn a 3D clip into an additive one (its differences from a reference pose) to layer over other "
                       "clips; writes a new file.";
        info.description =
            "Writes a new `factoria.anim3d/1` clip marked `additive` and leaves `clip` alone. `reference` is what the "
            "differences are taken from: \"first\" (default, the clip's first frame), \"rest\" (the bind pose) or "
            "{clip, time} (a frame of another clip, e.g. the idle it will play over). Playing the result on an "
            "additive layer over the reference gives the original again. `out` defaults to "
            "<clip>_additive.anim.json. Result: `report` {bones, keys, maxRotationError (degrees), "
            "maxTranslationError, maxScaleError, maxWeightError} and `notes`; dryRun: true reports without writing. "
            "Docs: docs/animation/ANIMATION_3D_LAYERS.md." FA_COMMAND_DETAILS
            "The keys are reduced while rotations stay within `tolerance` degrees and translations within "
            "`translationTolerance` units, measured on a grid of `fps` frames per second. The recipe is recorded, so "
            "assets.regenerate makes it again. Example: {\"clip\": \"anim/hero_hit.anim.json\"}" +
            kUndoNote;
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"clip"})},
             {"properties",
              obj({{"clip", path_property("read", "The 3D clip to take the differences of (.anim.json).")},
                   {"reference",
                    Json::object({{"description", "\"first\" (default), \"rest\" or {clip, time}."}})},
                   {"out", path_property("write", "Where to write the additive clip (ending in .anim.json).")},
                   {"rig", path_property("read", "The baked rig whose bones the clip drives (default: the clip's own).")},
                   {"tolerance",
                    num_prop("Degrees a rotation may be off after key reduction (default 0.25).", 0, 45)},
                   {"translationTolerance",
                    num_prop("Model units a translation may be off (default 0.001).", 0, 10)},
                   {"fps", num_prop("Frames per second of the work grid (default 60).", 1, 240)},
                   {"dryRun", bool_prop("Only report what would be written.")},
                   {"overwrite", bool_prop("Replace the file at `out` if it exists.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return make_additive_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kAimName;
        info.category = "anim";
        info.readOnly = false;
        info.summary = "Make the poses of an aim offset (a rig turning its spine, neck and arms by yaw and pitch) and "
                       "the animation graph layer that blends them.";
        info.description =
            "Writes one additive pose clip per yaw and pitch of a grid and a layer into the graph file `out` (default "
            "anim/<rig>_<layer>.animgraph.json; an existing graph keeps everything else): a 2d grid blend on an "
            "additive model-space layer, read from two parameters in degrees (aimYaw positive to the character's "
            "left, aimPitch positive up). Result: `animator` {model, graph, clips} for the entity, `poses`, `shares` "
            "(the part of the angle each bone takes) and `notes`. In a script, entity.animator.aim(point, {yaw, "
            "pitch}) sets the parameters. Docs: docs/animation/ANIMATION_3D_LAYERS.md." FA_COMMAND_DETAILS
            "Along every chain of the chosen `bones` the shares add up to the whole angle, so the head (spine, neck, "
            "head) and the hands (spine, arm) both turn by it. `yaw` and `pitch` are the range of the grid, a number "
            "for both sides or [min, max] (default [-90, 90] and [-60, 60]); `poses` is [columns, rows] (default "
            "[5, 3]; 2 to 9 on each side and at most 64 poses). dryRun: true only reports. Example: "
            "{\"rig\": \"assets/models/hero.rig.glb\"}" +
            kUndoNote;
        const Json range = Json::object({{"description", "A number (both sides) or [min, max], degrees."}});
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              obj({{"rig", path_property("read", "The baked rig: a .rig.glb or the .rig.json that bakes it.")},
                   {"model", path_property("read", "The same as `rig`, by the name the Animator uses.")},
                   {"yaw", range},
                   {"pitch", range},
                   {"bones", Json::object({{"type", "array"},
                                           {"items", Json::object({{"type", "string"}})},
                                           {"description", "Bones or roles that turn (default spine, neck, head, "
                                                           "arm_upper)."}})},
                   {"poses", Json::object({{"type", "array"},
                                           {"items", Json::object({{"type", "integer"}})},
                                           {"description", "[columns of yaw, rows of pitch], default [5, 3]."}})},
                   {"out", path_property("write", "The graph file that gets the layer (.animgraph.json).")},
                   {"layer", str_prop("The layer's name, also in the clip names (default \"aim\").")},
                   {"params", Json::object({{"type", "array"},
                                            {"items", Json::object({{"type", "string"}})},
                                            {"description", "The yaw and pitch parameters (default aimYaw, "
                                                            "aimPitch)."}})},
                   {"dryRun", bool_prop("Only report what would be written.")},
                   {"overwrite", bool_prop("Replace the pose clips and the layer if they exist.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return aim_offset_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kMakeName, writes_project()}, {kAimName, writes_project()}});
}

}  // namespace fa::assets_detail
