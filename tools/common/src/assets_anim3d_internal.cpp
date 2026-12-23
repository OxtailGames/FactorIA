// The helpers of the anim3d.* commands that more than one file of them uses (assets_anim3d.cpp, assets_anim3d_extra.cpp).
#include "assets_anim3d_internal.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <set>
#include <span>

#include "assets_shots.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d_motion_db.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/skeleton.h"
#include "fa/tooling/model_view.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/rig_bake.h"
#include "picture_canvas.h"
#include "util.h"

namespace fa::assets_detail {

using picture::Canvas;

Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str_prop(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json bool_prop(const char* what) { return Json::object({{"type", "boolean"}, {"description", what}}); }
Json num_prop(const char* what, double lo, double hi) {
    return Json::object({{"type", "number"}, {"minimum", lo}, {"maximum", hi}, {"description", what}});
}
Json obj_prop(const char* what) { return Json::object({{"type", "object"}, {"description", what}}); }

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

double number_arg(const char* command, const Json& a, const char* key, double def, double lo, double hi,
                  const char* hint) {
    if (!a.contains(key) || a[key].is_null()) return def;
    if (!a[key].is_number())
        fail("invalid_argument",
             std::string(command) + ": `" + key + "` must be a number, got " + describe_json_value(a[key]) + ".", hint);
    const double v = a[key].get<double>();
    if (!(v >= lo && v <= hi))
        fail("invalid_argument", std::format("{}: `{}` must be from {} to {}, got {}.", command, key, lo, hi, v), hint);
    return v;
}

// ---- files --------------------------------------------------------------------------------------------------------------------------------

Json issues_json(const std::vector<ClipIssue>& issues) {
    Json list = Json::array();
    for (const ClipIssue& i : issues)
        list.push_back(obj({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return list;
}

std::string clip_path_arg(const char* command, const Json& a, const char* key) {
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        fail("invalid_argument", std::string(command) + ": give `" + key + "`, the clip file.", kClipHint);
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok() || norm->empty())
        fail("invalid_argument",
             std::string(command) + ": `" + key + "` '" + a[key].get<std::string>() +
                 "' is not a path inside the project.",
             kClipHint);
    if (!ends_with(to_lower(*norm), kClipSuffix))
        fail("invalid_argument", std::string(command) + ": `" + key + "` '" + *norm + "' does not end in .anim.json.",
             kClipHint);
    return *norm;
}

std::string motion_db_path_arg(const char* command, const Json& a, const char* key) {
    const char* hint = "Motion databases end in .motiondb.json, e.g. \"anim/hero.motiondb.json\".";
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        fail("invalid_argument", std::string(command) + ": give `" + key + "`, the motion database file.", hint);
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok() || norm->empty())
        fail("invalid_argument",
             std::string(command) + ": `" + key + "` '" + a[key].get<std::string>() +
                 "' is not a path inside the project.",
             hint);
    if (!ends_with(to_lower(*norm), kMotionDbSuffix))
        fail("invalid_argument",
             std::string(command) + ": `" + key + "` '" + *norm + "' does not end in .motiondb.json.", hint);
    return *norm;
}

const JsonFormat& motion_db_format() {
    static const JsonFormat format = [] {
        JsonFormat f;
        f.rowLength = [](std::span<const std::string> path, const Json&, const Json&) {
            return !path.empty() && path.back() == "features" ? int(kMotionFeatureFloats) : 0;
        };
        return f;
    }();
    return format;
}

std::vector<std::string> clip3d_files(const std::string& projectDir) {
    ProjectRootGuard root(projectDir);
    std::vector<std::string> out;
    for (const std::string& f : fs::list(".", true, ".json")) {
        if (!ends_with(to_lower(f), kClipSuffix)) continue;
        auto text = fs::read_text(f);
        if (!text.ok()) continue;
        auto json = parse_json(*text, f);
        if (json.ok() && is_anim3d_json(*json)) out.push_back(f);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// The clip file as JSON.
Json read_clip_json(const std::string& projectDir, const std::string& rel) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        const std::vector<std::string> all = clip3d_files(projectDir);
        fail("not_found", "'" + rel + "' does not exist.",
             all.empty() ? "anim3d.generate makes a clip from a rig; anim3d.create writes an empty one."
                         : did_you_mean(rel, all) + " 3D clips: " + join(all, ", ") + ".");
    }
    auto json = parse_json(*text, rel);
    if (!json.ok())
        fail("invalid_document", json.error().message,
             json.error().hint.empty() ? "Fix the JSON syntax; schemas/anim3d.schema.json describes the format."
                                       : json.error().hint);
    if (!is_anim3d_json(*json))
        fail("invalid_argument",
             "'" + rel + "' is not a 3D bone clip (its `format` is not \"" + std::string(kAnim3DFormat) + "\").",
             "A 2D clip (\"factoria.anim/1\") is edited with the anim.* commands; anim3d.create writes a 3D one.");
    return std::move(*json);
}

std::shared_ptr<const Anim3DClip> parse_clip_or_fail(const Json& json, const std::string& rel) {
    std::vector<ClipIssue> issues;
    auto clip = parse_anim3d(json, rel, &issues);
    if (!clip.ok())
        throw CommandError("invalid_document", clip.error().message,
                           clip.error().hint.empty() ? "schemas/anim3d.schema.json describes the format."
                                                     : clip.error().hint,
                           obj({{"path", rel}, {"issues", issues_json(issues)}}));
    return *clip;
}

std::shared_ptr<const Anim3DClip> read_clip(const std::string& projectDir, const std::string& rel) {
    return parse_clip_or_fail(read_clip_json(projectDir, rel), rel);
}

void check_can_write(const char* command, const std::string& projectDir, const std::string& rel, bool overwrite) {
    std::error_code ec;
    (void)project_write_file(projectDir, rel);  // refused before any work: managed folders, links out of the project
    if (!overwrite && stdfs::exists(project_file(projectDir, rel), ec))
        fail("exists", std::string(command) + ": '" + rel + "' already exists.",
             "Pass overwrite: true to replace it, or choose another path.");
}

// Writes the clip and its record in assets.json. `made` is the provenance of a clip a command made again from a recipe (anim3d.generate,
// anim3d.retarget); null for every edit: the clip then keeps its record, minus the recipe (a stale hand edit must not be overwritten by
// assets.regenerate), and a clip without a record gets "original" (made by hand with the anim3d commands).
// Returns the provenance the clip had before (null when it had none): the undo puts it back. `exact` (anim3d.restore) sets the provenance to `made`
// as it is, null removing it, instead of the rules above.
Json write_clip_json(const std::string& projectDir, const std::string& rel, const Json& json, const Json& made,
                     bool exact, const JsonFormat* format) {
    require_usable_manifest(
        projectDir);  // before any file changes: a broken assets.json must not leave a written clip and an error
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel),
                                    format ? dump_json(json, *format) : dump_json(json), &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    clear_anim3d_cache();  // the next load reads the file again, whatever its modification time says
    ProjectRootGuard root(projectDir);
    Json previous = nullptr;
    auto r = assets::update_entry(rel, [&](Json& e) {
        if (e.contains("provenance") && e["provenance"].is_object()) previous = e["provenance"];
        if (exact) {
            if (made.is_object())
                e["provenance"] = made;
            else
                e.erase("provenance");
            return;
        }
        if (made.is_object()) {
            e["provenance"] = made;
            return;
        }
        if (e.contains("provenance") && e["provenance"].is_object()) {
            Json& p = e["provenance"];
            if (p.contains("recipe")) {
                p.erase("recipe");
                const std::string note = "Edited by hand with the anim3d commands after it was made; the recipe was "
                                         "removed so assets.regenerate does not overwrite the edit.";
                p["notes"] =
                    p.contains("notes") && p["notes"].is_string() ? p["notes"].get<std::string>() + " " + note : note;
            }
            return;
        }
        e["provenance"] = obj({{"origin", "original"},
                               {"ai", false},
                               {"kind", "anim3d"},
                               {"provider", "factoria anim3d"},
                               {"license", "CC0-1.0"},
                               {"author", "factoria"},
                               {"notes", "Keyed with the anim3d commands."},
                               {"date", assets::today()}});
    });
    if (!r.ok())
        fail("failed", "The clip '" + rel + "' was written, but assets.json was not updated: " + r.error().message,
             r.error().hint);
    return previous;
}

// The provenance of a clip anim3d.generate or anim3d.retarget made: the recipe holds the call and the SHA-256 of the rigs and the source clip.
Json made_clip_provenance(const std::string& projectDir, const char* command, Json recipeArgs,
                          const std::vector<std::string>& inputs, const std::string& notes) {
    return obj({{"origin", "original"},
                {"ai", false},
                {"kind", "anim3d"},
                {"provider", std::string("factoria ") + command},
                {"license", "CC0-1.0"},
                {"author", "factoria"},
                {"notes", notes},
                {"date", assets::today()},
                {"recipe", make_recipe(projectDir, command, std::move(recipeArgs), inputs)}});
}

// The clip file as it is now, or null when it does not exist or is not readable JSON: what anim3d.restore puts back.
Json clip_before(const std::string& projectDir, const std::string& rel) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) return nullptr;
    auto json = parse_json(*text, rel);
    return json.ok() ? *json : Json(nullptr);
}

// {command, args} that puts the clip back to `before` (null = the file did not exist: delete it). Every writing anim3d.* command returns it
// as `undo`, so an editor or an AI can step back; the result of calling it carries the undo that goes forward again.
// `provenance` is the record the clip had in assets.json (null = none), so the undo puts the recipe back too.
Json undo_restore(const std::string& rel, const Json& before, const Json& provenance) {
    return obj(
        {{"command", "anim3d.restore"}, {"args", obj({{"path", rel}, {"clip", before}, {"provenance", provenance}})}});
}

// ---- graph files -------------------------------------------------------------------------------------------------------------------------
std::string graph_path_arg(const char* command, const Json& a, const char* key) {
    const char* hint = "Animation graph files end in .animgraph.json, e.g. \"anim/hero_locomotion.animgraph.json\".";
    if (!a[key].is_string() || a[key].get<std::string>().empty())
        fail("invalid_argument", std::string(command) + ": `" + key + "` must be the path of a graph file.", hint);
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok() || norm->empty() || !ends_with(to_lower(*norm), kGraphSuffix))
        fail("invalid_argument",
             std::string(command) + ": `" + key + "` '" + a[key].get<std::string>() +
                 "' is not a .animgraph.json file inside the project.",
             hint);
    return *norm;
}

// The graph file as it is (null: there is none). One that exists and cannot be read is never replaced: its undo would
// delete it.
Json graph_before(const char* command, const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    if (!stdfs::exists(project_file(projectDir, rel), ec)) return nullptr;
    Json before = clip_before(projectDir, rel);
    if (!before.is_object())
        fail("invalid_document", std::string(command) + ": '" + rel + "' exists and is not a JSON object.",
             "Fix or delete the file, or give another path.");
    return before;
}

std::string first_graph_error(const Json& graph) {
    AnimGraphAsset asset;
    for (const AnimGraphIssue& issue : parse_anim_graph(graph, asset))
        if (!issue.warning) return issue.pointer + ": " + issue.message + " " + issue.hint;
    return "";
}

// Puts back the clips a call had written when a later file of it fails, newest first, and throws that failure again with
// what could not be put back. An entry without `provenance` is the file that was being written: its record did not change.
[[noreturn]] void take_back(const std::string& projectDir, const Json& done, const CommandError& why) {
    std::string left;
    for (std::size_t i = done.size(); i-- > 0;) {
        const Json& d = done[i];
        const std::string path = d["path"].get<std::string>();
        const stdfs::path file = project_write_file(projectDir, path);
        std::error_code ec;
        std::string err;
        bool ok = true;
        // The file that could not be written (open in another program) still holds what it had: leave it alone.
        const bool untouched =
            !d.contains("provenance") && !d["before"].is_null() && clip_before(projectDir, path) == d["before"];
        if (untouched) continue;
        if (!d["before"].is_null())
            ok = tooling_detail::write_file(file, dump_json(d["before"]), &err);
        else if (stdfs::is_regular_file(file, ec))
            ok = stdfs::remove(file, ec);
        if (d.contains("provenance")) {
            ProjectRootGuard root(projectDir);
            ok = assets::update_entry(path,
                                      [&](Json& e) {
                                          if (d["provenance"].is_object())
                                              e["provenance"] = d["provenance"];
                                          else
                                              e.erase("provenance");
                                      })
                     .ok() &&
                 ok;
        }
        if (!ok) left += (left.empty() ? "" : ", ") + path;
    }
    clear_anim3d_cache();
    throw CommandError(why.code,
                       std::string(why.what()) +
                           (left.empty() ? std::string(" Nothing of this call was left written.")
                                         : " These were written and could not be put back, so delete or restore them "
                                           "by hand: " +
                                               left + "."),
                       why.hint, why.data);
}

// ---- rigs ---------------------------------------------------------------------------------------------------------------------------------

RigHold load_rig_arg(const char* command, const std::string& projectDir, const std::string& arg, const char* key) {
    auto norm = fs::normalize_checked(arg);
    if (!norm.ok() || norm->empty())
        fail("invalid_argument",
             std::string(command) + ": `" + key + "` '" + arg + "' is not a path inside the project.",
             "A baked rig, e.g. \"assets/models/hero.rig.glb\", or its rig document \"assets/models/hero.rig.json\".");
    std::string glb = *norm;
    if (ends_with(to_lower(glb), kRigDocSuffix)) {
        std::vector<RigIssue> issues;
        auto doc = load_rig_document(projectDir, glb, &issues);
        if (!doc.ok()) fail("invalid_document", std::string(command) + ": " + doc.error().message, doc.error().hint);
        glb = rig_document_output(*doc, glb);
    }
    const std::string lower = to_lower(glb);
    if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf"))
        fail("invalid_argument", std::string(command) + ": `" + key + "` '" + glb + "' is not a skinned model.",
             "Give the .glb that rig.bake wrote (<name>.rig.glb), or the .rig.json that bakes it.");
    std::error_code ec;
    if (!stdfs::exists(project_file(projectDir, glb), ec)) {
        std::vector<std::string> all;
        {
            ProjectRootGuard root(projectDir);
            for (const std::string& f : fs::list(".", true, ".glb"))
                if (ends_with(to_lower(f), ".rig.glb")) all.push_back(f);
        }
        std::sort(all.begin(), all.end());
        fail("not_found", std::string(command) + ": '" + glb + "' does not exist.",
             all.empty() ? "rig.bake writes it from a rig document (rig.create makes both)."
                         : did_you_mean(glb, all) + " Baked rigs: " + join(all, ", ") + ".");
    }
    RigHold hold;
    hold.path = glb;
    {
        ProjectRootGuard root(projectDir);
        auto sk = load_skeleton(glb, assets_detail::project_import_limits_or_default(projectDir));
        if (!sk.ok()) fail("invalid_document", std::string(command) + ": " + sk.error().message, sk.error().hint);
        hold.skeleton = *sk;
    }
    if (hold.skeleton->skins.empty())
        fail("invalid_argument", std::string(command) + ": '" + glb + "' has no skin, so it has no bones to animate.",
             "Use the .glb that rig.bake wrote from a rig document.");
    hold.rig = make_rig3d(*hold.skeleton, 0);
    return hold;
}

RigHold rig_from_args(const char* command, const std::string& projectDir, const Json& a, const char* key) {
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        fail("invalid_argument",
             std::string(command) + ": give `" + key + "`, the baked rig (a .rig.glb or the .rig.json that bakes it).",
             "Example: {\"" + std::string(key) + "\":\"assets/models/hero.rig.glb\"}.");
    return load_rig_arg(command, projectDir, a[key].get<std::string>(), key);
}

std::string stem_of(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    const std::string name = path.substr(slash == std::string::npos ? 0 : slash + 1);
    for (const char* suffix : {".rig.glb", ".rig.json", ".glb", ".gltf", ".anim.json"})
        if (ends_with(to_lower(name), suffix)) return name.substr(0, name.size() - std::string_view(suffix).size());
    return name;
}

Json bone_list(const Rig3D& rig) {
    Json list = Json::array();
    for (const std::string& n : rig.bone_names()) list.push_back(n);
    return list;
}

Json string_list(const std::vector<std::string>& v) {
    Json j = Json::array();
    for (const std::string& s : v) j.push_back(s);
    return j;
}

std::string join_numbers(const std::vector<double>& v) {
    std::string out;
    for (double d : v) out += (out.empty() ? "" : ", ") + std::format("{:.0f}", d);
    return out;
}

Json marker_list(const std::vector<AnimMarker>& markers) {
    Json list = Json::array();
    for (const AnimMarker& m : markers) list.push_back(obj({{"name", m.name}, {"time", round_to(m.time, 4)}}));
    return list;
}

Json clip_summary(const Anim3DClip& c) {
    std::set<std::string> bones;
    std::size_t keys = 0;
    for (const Anim3DTrack& t : c.tracks) {
        bones.insert(t.bone);
        keys += t.keys.size();
    }
    Json out = obj({{"duration", round_to(c.duration, 4)},
                    {"loop", c.loop},
                    {"rotation", c.quat ? "quat" : "euler"},
                    {"groundSpeed", round_to(c.groundSpeed, 4)},
                    {"tracks", c.tracks.size()},
                    {"bones", bones.size()},
                    {"keys", keys},
                    {"events", c.events.size()},
                    {"contacts", c.contacts.size()},
                    {"markers", c.markers.size()}});
    if (c.groundHeading != 0.0f) out["groundHeading"] = round_to(c.groundHeading, 4);
    if (c.is_additive()) out["additive"] = c.additive;
    return out;
}

// The index in doc["tracks"] of the track for (bone, channel), or -1. A weights track is one per morph `target` of the node `bone`.
int find_track_json(const Json& doc, const std::string& bone, Anim3DChannel channel, const std::string& target) {
    if (!doc.contains("tracks") || !doc["tracks"].is_array()) return -1;
    for (std::size_t i = 0; i < doc["tracks"].size(); ++i) {
        const Json& t = doc["tracks"][i];
        const std::string c =
            t.contains("channel") && t["channel"].is_string() ? t["channel"].get<std::string>() : "rotation";
        if (!t.contains("bone") || t["bone"] != bone || c != anim3d_channel_name(channel)) continue;
        if (channel == Anim3DChannel::Weights && !(t.contains("target") && t["target"] == target)) continue;
        return int(i);
    }
    return -1;
}

Json round_floats(const std::array<float, 4>& v, int comps) {
    Json out = Json::array();
    for (int i = 0; i < comps; ++i) out.push_back(round_to(double(v[std::size_t(i)]), 5));
    return out;
}

// Checks the edited document with the loader's rules (a refused edit leaves the file as it was), writes it canonical and builds the result.
// `exactProvenance` (anim3d.restore only) sets the clip's record to that object, or removes it when null, instead of the usual rules.
Json commit_clip(const std::string& projectDir, const std::string& rel, const Json& before, const Json& edited,
                 Json extra, const Json* exactProvenance) {
    const auto clip = parse_clip_or_fail(edited, rel);
    const Json prevProv =
        write_clip_json(projectDir, rel, anim3d_to_json(*clip), exactProvenance ? *exactProvenance : Json(nullptr),
                        exactProvenance != nullptr);
    Json r = clip_summary(*clip);
    r["path"] = rel;
    for (auto it = extra.begin(); it != extra.end(); ++it) r[it.key()] = *it;
    r["undo"] = undo_restore(rel, before, prevProv);
    return r;
}

// Sets (or adds) the key at time `t` of the (bone, channel) track in `doc`; interp "" keeps what an existing key has.
void put_key(Json& doc, const std::string& bone, Anim3DChannel channel, double t, const Json& value,
             const std::string& interp, const std::string& target) {
    if (!doc.contains("tracks") || !doc["tracks"].is_array()) doc["tracks"] = Json::array();
    int index = find_track_json(doc, bone, channel, target);
    if (index < 0) {
        Json track = obj({{"bone", bone}, {"channel", anim3d_channel_name(channel)}, {"keys", Json::array()}});
        if (channel == Anim3DChannel::Weights) track["target"] = target;
        doc["tracks"].push_back(track);
        index = int(doc["tracks"].size()) - 1;
    }
    Json& keys = doc["tracks"][std::size_t(index)]["keys"];
    bool done = false;
    for (Json& old : keys)
        if (std::fabs(old["t"].get<double>() - t) < kTimeEps) {
            old["value"] = value;
            old.erase("in");
            old.erase("out");
            if (!interp.empty()) old["interp"] = interp;
            done = true;
            break;
        }
    if (!done) {
        Json key = obj({{"t", t}, {"value", value}});
        if (!interp.empty()) key["interp"] = interp;
        keys.push_back(key);
    }
    std::stable_sort(keys.begin(), keys.end(),
                     [](const Json& x, const Json& y) { return x["t"].get<double>() < y["t"].get<double>(); });
}

// The baked rig a command works with: `rig`, else the one the clip records.
RigHold rig_for_clip(const char* command, const std::string& projectDir, const Json& a, const Anim3DClip& clip) {
    if (a.contains("rig") && a["rig"].is_string() && !a["rig"].get<std::string>().empty())
        return load_rig_arg(command, projectDir, a["rig"].get<std::string>(), "rig");
    if (!clip.rig.empty()) return load_rig_arg(command, projectDir, clip.rig, "rig");
    fail("invalid_argument", std::string(command) + ": give `rig`, the baked rig of the clip.",
         "The clip names no rig of its own. Example: {\"rig\":\"assets/models/hero.rig.glb\"}.");
}

double time_arg(const char* command, const Json& a, const Anim3DClip& clip) {
    if (!a.contains("time") || !a["time"].is_number())
        fail("invalid_argument", std::string(command) + ": give `time`, the second of the clip to key.",
             "Example: \"time\":0.5.");
    return round_to(number_arg(command, a, "time", 0.0, 0.0, double(clip.duration),
                               "Seconds into the clip, from 0 to its duration."),
                    4);
}

namespace {

bool in_contact(const Anim3DContact& c, float t) {
    if (c.from <= c.to) return t >= c.from && t <= c.to;
    return t >= c.from || t <= c.to;  // wraps through the end of a looping clip
}

}  // namespace

// A baked rig with its bind mesh, or a CommandError that says what is wrong with it.
std::shared_ptr<Anim3DRigModel> rig_model_arg(const char* command, const std::string& projectDir,
                                              const std::string& arg, const char* key) {
    const RigHold hold = load_rig_arg(command, projectDir, arg, key);
    auto model = std::make_shared<Anim3DRigModel>();
    model->path = hold.path;
    model->skeleton = hold.skeleton;
    model->rig = make_rig3d(*model->skeleton, hold.rig.skin);
    GltfMesh glb;
    {
        ProjectRootGuard root(projectDir);
        auto mesh = read_gltf_mesh(model->path, assets_detail::project_import_limits_or_default(projectDir));
        if (!mesh.ok()) fail("failed", std::string(command) + ": " + mesh.error().message, mesh.error().hint);
        glb = std::move(*mesh);
    }
    std::size_t skinned = 0;
    for (const SkinVertices& sv : model->skeleton->skinVertices) skinned += sv.joints.size();
    if (skinned != glb.data.vertex_count())
        fail("failed",
             std::format("{}: '{}' has {} skinned vertices but {} in its mesh, so the skin cannot be applied.", command,
                         model->path, skinned, glb.data.vertex_count()),
             "Bake the rig again (rig.bake); the .glb must hold one skin and its mesh.");
    model->bind = std::move(glb.data);
    return model;
}

namespace {
constexpr int kHeader = 46, kPad = 8, kLabel = 34;
}  // namespace

namespace {
constexpr float kSpringStep = 1.0f / 60.0f;  // the engine's fixed step

float frame_time(const Anim3DClip& clip, int i, int frames) {
    return clip.loop ? clip.duration * float(i) / float(frames) : clip.duration * float(i) / float(frames - 1);
}

// The fixed step whose pose a frame at `t` shows.
int spring_step_of(float t) { return int(std::lround(double(t) * 60.0)); }
}  // namespace

int anim3d_spring_steps(const Anim3DClip& clip, const Anim3DSpringPreview& springs) {
    const double settle = std::ceil(double(std::clamp(springs.settle, 0.0f, 3600.0f)) * 60.0);
    const double last = std::ceil(double(std::clamp(clip.duration, 0.0f, 3600.0f)) * 60.0) + 1.0;
    return int(std::min(settle + last, 1e9));
}

Anim3DFilmstrip draw_anim3d_filmstrip(const Anim3DRigModel& model, const Anim3DClip& clip, const std::string& title,
                                      int frames, const std::vector<double>& yaws, int cell, double pitch,
                                      const Anim3DSpringPreview* springs, const Pose* under) {
    Anim3DFilmstrip out;
    const SkeletonAsset& sk = *model.skeleton;
    const Anim3DBinding binding = bind_anim3d(clip, sk);
    out.missing = binding.missing;
    std::vector<MeshData> posed;
    std::vector<float>& times = out.times;
    std::vector<Pose> poses(std::size_t(std::max(frames, 0)));
    for (int i = 0; i < frames; ++i) times.push_back(frame_time(clip, i, frames));
    const auto clip_pose = [&](float t) {
        Pose pose = model.rig.rest;
        sample_anim3d(clip, binding, sk, t, pose);
        if (!under) return pose;
        Pose over = *under;
        add_pose_difference(model.rig.rest, pose, over);
        return over;
    };
    if (springs) {
        // One simulation through the clip: the chains are put on the pose at time 0 and held there for `settle` seconds, then the
        // clip runs at the fixed step and each frame keeps the swung pose of the step nearest to its time.
        SpringBones sb = springs->settings;
        sb.rt = {};
        const Mat4 standing = Mat4::identity();
        const Pose first = clip_pose(0.0f);
        const int settleSteps = int(std::ceil(double(std::clamp(springs->settle, 0.0f, 3600.0f)) * 60.0));
        for (int s = 0; s < settleSteps; ++s) spring_bones_step_pose(sb, model.skeleton, first, standing, kSpringStep);
        int lastStep = 0;
        for (float t : times) lastStep = std::max(lastStep, spring_step_of(t));
        for (int s = 0; s <= lastStep; ++s) {
            const Pose solved = clip_pose(std::min(float(s) * kSpringStep, clip.duration));
            const Pose& swung = spring_bones_step_pose(sb, model.skeleton, solved, standing, kSpringStep);
            for (int i = 0; i < frames; ++i)
                if (spring_step_of(times[std::size_t(i)]) == s) poses[std::size_t(i)] = swung;
        }
        out.springs = sb.status;
    } else {
        for (int i = 0; i < frames; ++i) poses[std::size_t(i)] = clip_pose(times[std::size_t(i)]);
    }
    for (const Pose& pose : poses) posed.push_back(skin_rig_mesh(model, pose));
    // One framing for every pose, so the motion reads across the strip: centred on the first pose horizontally, the sphere that holds them all.
    ModelViewFrame frame;
    {
        Vec3 lo = posed.front().bmin, hi = posed.front().bmax;
        for (const MeshData& m : posed) {
            lo = min(lo, m.bmin);
            hi = max(hi, m.bmax);
        }
        frame.center = {(posed.front().bmin.x + posed.front().bmax.x) * 0.5f, (lo.y + hi.y) * 0.5f,
                        (posed.front().bmin.z + posed.front().bmax.z) * 0.5f};
        double radius = 0.05;
        for (const MeshData& m : posed)
            for (std::size_t v = 0; v + 2 < m.positions.size(); v += 3) {
                const double dx = m.positions[v] - frame.center.x, dy = m.positions[v + 1] - frame.center.y,
                             dz = m.positions[v + 2] - frame.center.z;
                radius = std::max(radius, std::sqrt(dx * dx + dy * dy + dz * dz));
            }
        frame.radius = radius;
    }

    // One angle: the poses fill a grid (4 across at most). Several angles: one row of `frames` poses per angle.
    const bool several = yaws.size() > 1;
    const int columns = several ? frames : frames <= 4 ? frames : frames <= 6 ? 3 : 4;
    const int rows = several ? int(yaws.size()) : (frames + columns - 1) / columns;
    const int width = columns * cell + (columns + 1) * kPad,
              height = kHeader + rows * (cell + kLabel) + (rows + 1) * kPad;
    Canvas canvas(width, height, {22, 24, 28});
    ModelViewOptions vo;
    vo.width = vo.height = cell;
    vo.pitchDeg = pitch;
    vo.shaded = true;
    vo.ground = true;
    vo.center = frame.center;
    vo.radius = frame.radius;
    vo.supersample = cell > 320 ? 1 : 2;
    const int cells = several ? rows * frames : frames;
    for (int n = 0; n < cells; ++n) {
        const int i = several ? n % frames : n;
        const double cellYaw = several ? yaws[std::size_t(n / frames)] : yaws.front();
        vo.yawDeg = cellYaw;
        ModelViewItem item;
        item.mesh = &posed[std::size_t(i)];
        const Image cellImage = render_model_view({item}, vo);
        const int col = several ? i : n % columns, row = several ? n / frames : n / columns;
        const int x = kPad + col * (cell + kPad), y = kHeader + kPad + row * (cell + kLabel + kPad);
        draw_over(canvas.img, cellImage, x, y);
        canvas.rect(x, y + cell, x + cell - 1, y + cell + kLabel - 1, {30, 33, 39});
        canvas.text(std::format("{} / {}   t {:.2f} s", i + 1, frames, times[std::size_t(i)]), x + 6, y + cell + 4, 12,
                    {170, 178, 190});
        if (several) canvas.text(std::format("yaw {:.0f}", cellYaw), x + cell - 62, y + cell + 4, 12, {150, 170, 210});
        std::vector<std::string> planted;
        for (const Anim3DContact& c : clip.contacts)
            if (in_contact(c, times[std::size_t(i)])) planted.push_back(c.bone);
        if (!planted.empty())
            canvas.text("on ground: " + join(planted, ", "), x + 6, y + cell + 19, 12, {120, 200, 140});
    }
    canvas.text(title, kPad + 2, 6, 17, {235, 238, 245});
    canvas.text(std::format("{:.2f} s  {}   {} track{}   ground speed {:.2f} per s   rig {}{}", clip.duration,
                            clip.loop ? "loops" : "plays once", clip.tracks.size(), clip.tracks.size() == 1 ? "" : "s",
                            clip.groundSpeed, model.path, springs ? "   springs on" : ""),
                kPad + 2, 28, 13, {185, 192, 204});
    out.columns = columns;
    out.rows = rows;
    out.image = std::move(canvas.img);
    return out;
}

}  // namespace fa::assets_detail
