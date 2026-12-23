// The anim3d.* commands about locomotion blends: sync markers (anim3d.sync_markers), the mirrored copy of a clip
// (anim3d.mirror) and a whole walk/run blend space with its animation graph (anim3d.blend_space). Docs:
// docs/animation/ANIMATION_3D_BLEND.md.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <set>

#include "assets_anim3d_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/anim3d_gen.h"
#include "fa/scene/anim3d_gltf.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/skeleton.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kSyncName = "anim3d.sync_markers";
constexpr const char* kMirrorName = "anim3d.mirror";
constexpr const char* kSpaceName = "anim3d.blend_space";
constexpr const char* kGraphSuffix = ".animgraph.json";
constexpr std::size_t kMaxMarkers = 256;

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

// The average length of the legs of a rig (thigh to foot along the shin), 0 when it has none.
double leg_length(const Rig3D& rig) {
    double sum = 0;
    int count = 0;
    for (const char* side : {"l", "r"}) {
        const int thigh = rig.find_role("thigh", 0, side), shin = rig.find_role("shin", 0, side),
                  foot = rig.find_role("foot", 0, side);
        if (thigh < 0 || shin < 0 || foot < 0) continue;
        sum += double(length(rig.rest_head(shin) - rig.rest_head(thigh))) +
               double(length(rig.rest_head(foot) - rig.rest_head(shin)));
        ++count;
    }
    return count ? sum / count : 0.0;
}

// ---- anim3d.sync_markers ----------------------------------------------------------------------------------------------

std::vector<std::string> limbs_arg(const Json& a) {
    const char* hint = "The rig roles whose foot (or hand) plants are marked, e.g. [\"foot\"] or [\"foot\",\"hand\"].";
    if (!a.contains("limbs") || a["limbs"].is_null()) return {"foot"};
    const Json& list = a["limbs"];
    if (!list.is_array() || list.empty() || list.size() > 8)
        fail("invalid_argument",
             std::string(kSyncName) + ": /limbs must be a list of 1 to 8 role names, got " + describe_json_value(list) +
                 ".",
             hint);
    std::vector<std::string> out;
    for (std::size_t i = 0; i < list.size(); ++i) {
        if (!list[i].is_string() || list[i].get<std::string>().empty() || list[i].get<std::string>().size() > 32)
            fail("invalid_argument",
                 std::string(kSyncName) + ": /limbs/" + std::to_string(i) + " must be a role name, got " +
                     describe_json_value(list[i]) + ".",
                 hint);
        out.push_back(list[i].get<std::string>());
    }
    return out;
}

void check_limbs(const std::vector<std::string>& limbs, const SkeletonAsset& skeleton) {
    std::set<std::string> roles;
    for (const auto& node : skeleton.nodes)
        if (!node.role.empty() && (node.side == "l" || node.side == "r")) roles.insert(node.role);
    if (roles.empty()) return;  // a skin without roles: the names of the bones are all there is
    for (std::size_t i = 0; i < limbs.size(); ++i)
        if (!roles.count(limbs[i])) {
            const std::vector<std::string> known(roles.begin(), roles.end());
            fail("invalid_argument",
                 std::string(kSyncName) + ": /limbs/" + std::to_string(i) + ": the rig has no left or right '" +
                     limbs[i] + "'.",
                 did_you_mean(limbs[i], known) + " It has: " + join(known, ", ") + ".");
        }
}

std::vector<AnimMarker> given_markers(const Json& list, double duration) {
    const char* hint = "A marker is {\"name\":\"footL\",\"time\":0.12}: the moment a foot lands, in seconds.";
    if (!list.is_array() || list.size() > kMaxMarkers)
        fail("invalid_argument",
             std::format("{}: /markers must be a list of at most {} markers, got {}.", kSyncName, kMaxMarkers,
                         describe_json_value(list)),
             hint);
    std::vector<AnimMarker> out;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& m = list[i];
        const std::string at = std::string(kSyncName) + ": /markers/" + std::to_string(i);
        if (!m.is_object())
            fail("invalid_argument", at + " must be an object, got " + describe_json_value(m) + ".", hint);
        for (auto it = m.begin(); it != m.end(); ++it)
            if (it.key() != "name" && it.key() != "time")
                fail("invalid_argument", at + ": unknown key '" + it.key() + "'.",
                     did_you_mean(it.key(), std::vector<std::string>{"name", "time"}));
        if (!m.contains("name") || !m["name"].is_string() || m["name"].get<std::string>().empty() ||
            m["name"].get<std::string>().size() > 64)
            fail("invalid_argument", at + "/name must be a text of 1 to 64 characters.", hint);
        if (!m.contains("time") || !m["time"].is_number())
            fail("invalid_argument", at + "/time must be a number of seconds.", hint);
        const double t = m["time"].get<double>();
        if (!(t >= 0.0 && t <= duration + 1e-4))
            fail("invalid_argument",
                 std::format("{}/time is {}, outside the clip (0 to {:g} s).", at, m["time"].dump(), duration), hint);
        out.push_back({float(std::min(t, duration)), m["name"].get<std::string>()});
    }
    std::stable_sort(out.begin(), out.end(), [](const AnimMarker& x, const AnimMarker& y) { return x.time < y.time; });
    return out;
}

bool is_limb_marker(const std::string& name, const std::vector<std::string>& limbs) {
    return std::any_of(limbs.begin(), limbs.end(),
                       [&](const std::string& limb) { return name == limb + "L" || name == limb + "R"; });
}

// `found` in place of the markers of the same limbs in `kept`; the others stay.
std::vector<AnimMarker> merge_markers(std::vector<AnimMarker> kept, const std::vector<AnimMarker>& found,
                                      const std::vector<std::string>& limbs) {
    std::erase_if(kept, [&](const AnimMarker& m) { return is_limb_marker(m.name, limbs); });
    kept.insert(kept.end(), found.begin(), found.end());
    std::stable_sort(kept.begin(), kept.end(),
                     [](const AnimMarker& x, const AnimMarker& y) { return x.time < y.time; });
    return kept;
}

Json marker_array(const std::vector<AnimMarker>& markers) {
    Json list = Json::array();
    for (const AnimMarker& m : markers) list.push_back(obj({{"name", m.name}, {"time", round_to(m.time, 6)}}));
    return list;
}

struct Confidence {
    int level = 2;  // 0 low, 1 medium, 2 high
    std::vector<std::string> reasons;
    void at_most(int to, std::string why) {
        level = std::min(level, to);
        reasons.push_back(std::move(why));
    }
};

Json anim3d_sync_markers_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kSyncName, a, "",
                   {"path", "clip", "rig", "markers", "limbs", "detect", "contactHeight", "contactSpeed",
                    "minContactTime", "graph", "dryRun"});
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        fail("invalid_argument", std::string(kSyncName) + ": give `path`, the clip to mark.",
             "A 3D clip (\"anim/hero_walk.anim.json\"), or a .glb with `clip` naming one of its animations.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty())
        fail("invalid_argument",
             std::string(kSyncName) + ": `path` '" + a["path"].get<std::string>() +
                 "' is not a path inside the project.",
             kClipHint);
    const std::string rel = *norm;
    const std::string lower = to_lower(rel);
    const bool isClip = ends_with(lower, kClipSuffix);
    const bool isGltf = ends_with(lower, ".glb") || ends_with(lower, ".gltf");
    if (!isClip && !isGltf)
        fail("invalid_argument",
             std::string(kSyncName) + ": `path` '" + rel + "' is neither a .anim.json clip nor a .glb.",
             "Give a 3D clip file, or a skinned .glb with `clip` (the name of one of its animations).");
    std::string clipName;
    if (a.contains("clip") && !a["clip"].is_null()) {
        if (!a["clip"].is_string() || a["clip"].get<std::string>().empty())
            fail("invalid_argument", std::string(kSyncName) + ": `clip` must be the name of an animation of the .glb.",
                 "Example: \"clip\":\"Walk\".");
        clipName = a["clip"].get<std::string>();
    }
    if (isClip && !clipName.empty())
        fail("invalid_argument", std::string(kSyncName) + ": `clip` names a glTF animation, but `path` is a clip file.",
             "Leave `clip` out for a .anim.json, or give the .glb as `path`.");
    if (isGltf && clipName.empty())
        fail("invalid_argument", std::string(kSyncName) + ": `path` is a .glb, so give `clip`, the animation to mark.",
             "A wrong name lists the animations. Example: {\"path\":\"assets/models/hero.glb\",\"clip\":\"Walk\"}.");
    const bool given = a.contains("markers") && !a["markers"].is_null();
    const bool detect = tooling_detail::arg_bool(a, "detect", false);
    if (given)
        for (const char* key : {"detect", "limbs", "contactHeight", "contactSpeed", "minContactTime"}) {
            const bool set = a.contains(key) && !a[key].is_null() && !(std::string_view(key) == "detect" && !detect);
            if (set)
                fail("invalid_argument",
                     std::string(kSyncName) + ": /markers and /" + key + " contradict each other: markers given by " +
                         "hand are written as they are.",
                     "Give `markers`, or leave it out to have them found.");
        }
    const std::vector<std::string> limbs = limbs_arg(a);
    CleanOptions options;
    options.detectContacts = true;
    options.mergeContacts = false;
    options.sharpContacts = true;
    options.contactHeight =
        float(number_arg(kSyncName, a, "contactHeight", options.contactHeight, 0.0, 10.0, "Model units, e.g. 0.03."));
    options.contactSpeed =
        float(number_arg(kSyncName, a, "contactSpeed", options.contactSpeed, 0.0, 100.0, "Model units per second."));
    options.minContactTime =
        float(number_arg(kSyncName, a, "minContactTime", options.minContactTime, 0.0, 60.0, "Seconds."));
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    std::string graphRel;
    if (a.contains("graph") && !a["graph"].is_null()) {
        if (isClip)
            fail("invalid_argument",
                 std::string(kSyncName) +
                     ": `graph` is for the animations of a .glb; a clip file holds its own markers.",
                 "Leave `graph` out.");
        graphRel = graph_path_arg(kSyncName, a, "graph");
        (void)project_write_file(projectDir, graphRel);
    }

    // The clip, and the rig when there is one.
    std::shared_ptr<const Anim3DClip> source;
    RigHold rig;
    bool hasRig = false;
    std::vector<std::string> notes;
    const bool rigArg = a.contains("rig") && a["rig"].is_string() && !a["rig"].get<std::string>().empty();
    if (isClip) {
        source = read_clip(projectDir, rel);
        const bool needed = !given && (detect || source->contacts.empty());
        if (needed || rigArg) {
            rig = rig_for_clip(kSyncName, projectDir, a, *source);
            hasRig = true;
        } else if (!source->rig.empty()) {
            try {
                rig = load_rig_arg(kSyncName, projectDir, source->rig, "rig");
                hasRig = true;
            } catch (const CommandError& e) {
                notes.push_back("the clip's rig could not be loaded, so nothing was checked against it: " +
                                std::string(e.what()));
            }
        }
    } else {
        rig = load_rig_arg(kSyncName, projectDir, rigArg ? a["rig"].get<std::string>() : rel, rigArg ? "rig" : "path");
        hasRig = true;
        std::shared_ptr<const SkeletonAsset> sourceSkeleton = rig.skeleton;
        if (rig.path != rel) {
            std::error_code ec;
            if (!stdfs::exists(project_file(projectDir, rel), ec))
                fail("not_found", std::string(kSyncName) + ": '" + rel + "' does not exist.",
                     "Give the .glb that holds the animation as `path`.");
            ProjectRootGuard root(projectDir);
            auto sk = load_skeleton(rel, assets_detail::project_import_limits_or_default(projectDir));
            if (!sk.ok()) fail("invalid_document", std::string(kSyncName) + ": " + sk.error().message, sk.error().hint);
            sourceSkeleton = *sk;
        }
        auto made = anim3d_from_gltf(*sourceSkeleton, rig.rig, clipName);
        if (!made.ok())
            fail("invalid_argument", std::string(kSyncName) + ": " + made.error().message, made.error().hint);
        made->clip.rig = rig.path;
        notes = made->notes;
        source = std::make_shared<const Anim3DClip>(std::move(made->clip));
    }
    const double duration = source->duration;
    if (hasRig && !given) check_limbs(limbs, *rig.skeleton);

    // The markers asked for.
    std::string from;
    std::vector<AnimMarker> markers;
    std::vector<Anim3DContact> contacts = source->contacts;
    Confidence sure;
    double worstSlide = -1;
    if (given) {
        from = "given";
        markers = given_markers(a["markers"], duration);
    } else {
        if (!detect && !source->contacts.empty()) {
            from = "contacts";
            if (hasRig) worstSlide = double(foot_skate(*source, rig.rig).worstSlide);
        } else {
            from = "detected";
            // A cycle whose root travels is read standing still, so its feet go round across the seam.
            const std::optional<Anim3DClip> still = anim3d_in_place(*source, *rig.skeleton, options.fps);
            auto cleaned = clean_anim3d(still ? *still : *source, rig.rig, options);
            if (!cleaned.ok())
                fail("failed", std::string(kSyncName) + ": " + cleaned.error().message, cleaned.error().hint);
            contacts = cleaned->clip.contacts;
            if (!contacts.empty()) worstSlide = double(cleaned->report.worstSlideBefore);
        }
        Anim3DClip marked = *source;
        marked.contacts = contacts;
        marked.markers.clear();
        markers = anim3d_contact_markers(marked, hasRig ? rig.skeleton.get() : nullptr, limbs);
    }

    if (!given) {
        if (markers.empty())
            sure.at_most(0, "no plant of " + join(limbs, " or ") +
                                " was found (detection looks at the feet, and the fore legs of a quadruped)");
        for (const std::string& limb : limbs) {
            const auto count = [&](const char* side) {
                return std::count_if(markers.begin(), markers.end(),
                                     [&](const AnimMarker& m) { return m.name == limb + side; });
            };
            const auto left = count("L"), right = count("R");
            if ((left == 0) != (right == 0))
                sure.at_most(0, std::format("only {}{} was found", limb, left ? "L" : "R"));
            else if (left != right)
                sure.at_most(1, std::format("{} {}L and {} {}R", left, limb, right, limb));
        }
        const double legs = hasRig ? leg_length(rig.rig) : 0.0;
        if (!markers.empty() && worstSlide >= 0 && legs > 0) {
            if (worstSlide >= 0.25 * legs)
                sure.at_most(0, std::format("a planted foot slides {:.3f} units: check the plants", worstSlide));
            else if (worstSlide >= 0.05 * legs)
                sure.at_most(1, std::format("a planted foot slides {:.3f} units", worstSlide));
        }
    }
    const bool nothing = !given && markers.empty();

    // Two different moments at the same time give a synced blend no phase to measure.
    auto note_coinciding = [&](const std::vector<AnimMarker>& list) {
        for (std::size_t i = 1; i < list.size(); ++i)
            if (list[i].name != list[i - 1].name &&
                std::fabs(list[i].time - list[i - 1].time) <= 1e-4f * float(duration)) {
                notes.push_back("'" + list[i - 1].name + "' and '" + list[i].name +
                                "' are at the same moment: a synced blend cannot measure its phase between them and "
                                "plays this clip by normalized time.");
                return;
            }
    };

    Json r = obj({{"path", rel}, {"duration", round_to(duration, 4)}, {"source", from}});
    if (isGltf) r["animation"] = clipName;
    if (hasRig) r["rig"] = rig.path;
    if (!given) {
        Json list = Json::array();
        for (const Anim3DContact& k : contacts)
            list.push_back(obj({{"bone", k.bone}, {"from", round_to(k.from, 4)}, {"to", round_to(k.to, 4)}}));
        r["contactList"] = list;
        const char* levels[] = {"low", "medium", "high"};
        r["confidence"] = levels[sure.level];
        r["reasons"] = string_list(sure.reasons);
    }

    Json steps = Json::array();
    bool written = false;
    if (isClip) {
        const std::vector<AnimMarker> result =
            given ? markers : (nothing ? source->markers : merge_markers(source->markers, markers, limbs));
        note_coinciding(result);
        r["markerList"] = marker_list(result);
        if (nothing) {
            steps.push_back("Nothing was written: give `markers` by hand, or other thresholds with detect: true.");
        } else if (!dryRun) {
            const Json before = clip_before(projectDir, rel);
            Json doc = read_clip_json(projectDir, rel);
            if (result.empty())
                doc.erase("markers");
            else
                doc["markers"] = marker_array(result);
            const Json committed = commit_clip(projectDir, rel, before, doc);
            r["undo"] = committed["undo"];
            written = true;
            if (result.empty())
                steps.push_back("The clip has no markers of its own now: its foot contacts stand for footL and footR.");
        }
    } else {
        Json graph;
        std::vector<AnimMarker> result = markers;
        if (!graphRel.empty()) {
            graph = graph_before(kSyncName, projectDir, graphRel);
            if (graph.is_null())
                fail("not_found", std::string(kSyncName) + ": '" + graphRel + "' does not exist.",
                     "Write the graph first (anim3d.blend_space, or by hand), or leave `graph` out to get the block.");
            if (const std::string error = first_graph_error(graph); !error.empty())
                fail("invalid_document", std::string(kSyncName) + ": '" + graphRel + "' has errors, " + error,
                     "Fix the graph first.");
            std::vector<AnimMarker> old;
            if (graph.contains("markers") && graph["markers"].contains(clipName))
                for (const Json& m : graph["markers"][clipName])
                    old.push_back({float(m["time"].get<double>()), m["name"].get<std::string>()});
            if (!given) result = nothing ? std::move(old) : merge_markers(std::move(old), markers, limbs);
        }
        note_coinciding(result);
        r["markerList"] = marker_list(result);
        // Nothing found and nothing there: an empty list in the block would only look like a result.
        if (!nothing || !result.empty())
            r["block"] = obj({{"markers", Json::object({{clipName, marker_array(result)}})}});
        if (nothing) {
            steps.push_back("Nothing was written: give `markers` by hand, or other thresholds.");
        } else if (graphRel.empty()) {
            steps.push_back("A glTF file is not edited: put `block.markers` into the graph file the Animator names, or "
                            "call this again with `graph`.");
        } else if (!dryRun) {
            const Json before = graph;
            if (!graph.contains("markers")) graph["markers"] = Json::object();
            if (result.empty())
                graph["markers"].erase(clipName);
            else
                graph["markers"][clipName] = marker_array(result);
            if (graph["markers"].empty()) graph.erase("markers");
            write_graph_file(projectDir, graphRel, graph);
            r["graph"] = graphRel;
            r["undo"] = undo_restore(graphRel, before, nullptr);
            written = true;
        }
    }
    r["written"] = written;
    r["notes"] = string_list(notes);
    r["nextSteps"] = steps;
    return r;
}

// ---- anim3d.mirror ----------------------------------------------------------------------------------------------------

Json anim3d_mirror_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kMirrorName, a, "", {"path", "rig", "out", "overwrite"});
    const std::string rel = clip_path_arg(kMirrorName, a, "path");
    const std::string out = a.contains("out") && !a["out"].is_null() ? clip_path_arg(kMirrorName, a, "out") : rel;
    if (out != rel) check_can_write(kMirrorName, projectDir, out, tooling_detail::arg_bool(a, "overwrite", false));
    const auto clip = read_clip(projectDir, rel);
    const RigHold rig = rig_for_clip(kMirrorName, projectDir, a, *clip);
    std::vector<std::string> notes;
    Anim3DClip mirrored = mirror_anim3d_clip(*clip, rig.rig, &notes);
    if (mirrored.rig.empty()) mirrored.rig = rig.path;
    const Json json = anim3d_to_json(mirrored);
    const auto made = parse_clip_or_fail(json, out);
    Json r;
    if (out == rel) {
        r = commit_clip(projectDir, rel, clip_before(projectDir, rel), json);
    } else {
        const Json before = clip_before(projectDir, out);
        const Json recorded = made_clip_provenance(
            projectDir, "anim3d.mirror", recipe_args(a, {{"path", recipe_path(rel)}, {"rig", rig.path}, {"out", out}}),
            {recipe_path(rel), rig.path}, "Mirrored from " + rel + ".");
        const Json prevProv = write_clip_json(projectDir, out, json, recorded);
        r = clip_summary(*made);
        r["path"] = out;
        r["source"] = rel;
        r["undo"] = undo_restore(out, before, prevProv);
    }
    r["rig"] = rig.path;
    r["markerList"] = marker_list(made->markers);
    r["notes"] = string_list(notes);
    r["nextSteps"] = Json::array({"anim3d.preview {\"path\":\"" + out + "\"} draws the mirrored clip."});
    return r;
}

// ---- anim3d.blend_space -----------------------------------------------------------------------------------------------

struct Gait {
    const char* name;  // of the point
    const char* kind;  // of the generator
    double stride;     // by leg length
    double cadence;
    double duty;  // 0 = the generator's own
};

const Gait& gait_for(bool quad, double speedByLeg) {
    static constexpr Gait kBiped[] = {
        {"walk", "walk", 1.4, 0.9, 0.0}, {"jog", "run", 2.2, 1.3, 0.42}, {"run", "run", 3.0, 1.45, 0.0}};
    static constexpr Gait kQuad[] = {
        {"walk", "walk", 1.6, 0.8, 0.0}, {"trot", "trot", 2.0, 1.3, 0.0}, {"gallop", "gallop", 3.2, 2.0, 0.0}};
    const Gait* set = quad ? kQuad : kBiped;
    return set[speedByLeg <= 1.8 ? 0 : speedByLeg <= 3.4 ? 1 : 2];
}

std::string direction_suffix(double degrees) {
    static constexpr const char* kNames[] = {"forward", "forward_left", "left",  "back_left",
                                             "back",    "back_right",   "right", "forward_right"};
    const double eighth = degrees / 45.0;
    if (std::fabs(eighth - std::round(eighth)) < 1e-6) return std::string("_") + kNames[int(std::round(eighth)) % 8];
    return "_d" + std::to_string(int(std::lround(degrees)));
}

std::vector<double> directions_arg(const Json& a) {
    const char* hint = "true for the eight directions, or degrees: 0 forward, 90 left, 180 back, 270 right.";
    if (!a.contains("directions") || a["directions"].is_null()) return {};
    const Json& d = a["directions"];
    if (d.is_boolean()) {
        if (!d.get<bool>()) return {};
        return {0, 45, 90, 135, 180, 225, 270, 315};
    }
    if (!d.is_array() || d.empty() || d.size() > 16)
        fail("invalid_argument",
             std::string(kSpaceName) + ": /directions must be true or a list of 1 to 16 angles, got " +
                 describe_json_value(d) + ".",
             hint);
    std::vector<double> out;
    for (std::size_t i = 0; i < d.size(); ++i) {
        const std::string at = std::string(kSpaceName) + ": /directions/" + std::to_string(i);
        if (!d[i].is_number() || !(std::fabs(d[i].get<double>()) <= 360.0))
            fail("invalid_argument", at + " must be an angle from -360 to 360, got " + describe_json_value(d[i]) + ".",
                 hint);
        double v = d[i].get<double>();
        if (v < 0) v += 360.0;
        if (v >= 360.0) v -= 360.0;
        for (double other : out)
            if (std::fabs(other - v) < 1.0 || std::fabs(other - v) > 359.0)
                fail("invalid_argument", at + " repeats a direction of the list.", hint);
        out.push_back(v);
    }
    return out;
}

// (speed, index in the argument), ascending by speed; empty = the gaits' own.
std::vector<std::pair<double, std::size_t>> speeds_arg(const Json& a) {
    const char* hint = "Model units per second, ascending or not, e.g. [0, 1.2, 4]; 0 is the idle.";
    if (!a.contains("speeds") || a["speeds"].is_null()) return {};
    const Json& s = a["speeds"];
    if (!s.is_array() || s.empty() || s.size() > 16)
        fail("invalid_argument",
             std::string(kSpaceName) + ": /speeds must be a list of 1 to 16 numbers, got " + describe_json_value(s) +
                 ".",
             hint);
    std::vector<std::pair<double, std::size_t>> out;
    for (std::size_t i = 0; i < s.size(); ++i) {
        const std::string at = std::string(kSpaceName) + ": /speeds/" + std::to_string(i);
        if (!s[i].is_number() || !(s[i].get<double>() >= 0.0 && s[i].get<double>() <= 1000.0))
            fail("invalid_argument", at + " must be a speed from 0 to 1000, got " + describe_json_value(s[i]) + ".",
                 hint);
        const double v = s[i].get<double>();
        for (const auto& [other, index] : out)
            if (std::fabs(other - v) <= 0.05 * std::max(other, v))
                fail("invalid_argument", at + " is within 5% of another speed of the list.", hint);
        out.push_back({v, i});
    }
    std::sort(out.begin(), out.end());
    return out;
}

struct Point {
    std::string name, path;
    const Gait* gait = nullptr;  // null: the idle
    double asked = 0;            // speed
    double askedDirection = 0;
    std::size_t speedIndex = 0;  // in `speeds`, for the error that names it
    double speed = 0, direction = 0;
    bool reused = false;
    Json json, params;  // of a clip to write
};

// The clip of a moving point: the stride and cadence that give its speed, shortened while the legs cannot reach.
Anim3DClip generate_gait(const Rig3D& rig, const Point& p, double legs, Json& params) {
    const Gait& g = *p.gait;
    const double aside = std::fabs(double(det::sin(float(p.askedDirection * 3.14159265358979323846 / 180.0))));
    double stride = g.stride * legs * std::sqrt(p.asked / (g.stride * legs * g.cadence)) * (1.0 - 0.45 * aside);
    std::string message, hint;
    for (int attempt = 0; attempt < 12; ++attempt, stride *= 0.9) {
        stride = std::clamp(stride, 0.05 * legs, 10.0 * legs);
        const double cadence = p.asked / stride;
        if (cadence < 0.1 || cadence > 6.0) break;
        params = Json::object({{"strideLength", round_to(stride, 5)}, {"cadence", round_to(cadence, 5)}});
        if (g.duty > 0) params["duty"] = g.duty;
        if (p.askedDirection > 0)
            params["direction"] = p.askedDirection > 180 ? p.askedDirection - 360 : p.askedDirection;
        auto made = generate_anim3d(rig, g.kind, params);
        if (made.ok()) return std::move(*made);
        message = made.error().message;
        hint = made.error().hint;
    }
    fail("invalid_argument",
         std::format("{}: /speeds/{}: no {} of this rig goes at {:g} units per second{}{}", kSpaceName, p.speedIndex,
                     g.name, p.asked, message.empty() ? "." : ": ", message),
         hint.empty() ? std::format("Its legs are {:.2f} long: speeds from about {:.2f} to {:.2f} work.", legs,
                                    0.2 * legs, 8.0 * legs)
                      : hint);
}

// How fast and where a clip that already exists goes: what its root travels, else its ground speed, else what its planted
// feet show.
void measure_clip(const Anim3DClip& clip, const Rig3D& rig, bool idle, double& speed, double& direction) {
    const Anim3DRootMotion rm = anim3d_root_motion(clip);
    speed = 0;
    direction = 0;
    if (rm.found && std::hypot(rm.displacement.x, rm.displacement.z) > 0.05f) {
        speed = rm.groundSpeed;
        direction = double(det::atan2(rm.displacement.x, rm.displacement.z)) * 180.0 / 3.14159265358979323846;
    } else if (clip.groundSpeed > 0) {
        speed = clip.groundSpeed;
        direction = clip.groundHeading;
    } else if (!idle) {
        CleanOptions options;
        options.detectContacts = true;
        options.mergeContacts = false;
        auto cleaned = clean_anim3d(clip, rig, options);
        if (cleaned.ok()) speed = cleaned->report.groundSpeed;
        direction = clip.groundHeading;
    }
    if (direction < 0) direction += 360.0;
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

Json anim3d_blend_space_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kSpaceName, a, "", {"rig", "speeds", "directions", "out", "overwrite"});
    const std::vector<double> directions = directions_arg(a);
    const std::vector<std::pair<double, std::size_t>> speeds = speeds_arg(a);
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    std::string graphRel;
    if (a.contains("out") && !a["out"].is_null()) {
        graphRel = graph_path_arg(kSpaceName, a, "out");
        (void)project_write_file(projectDir, graphRel);
    }
    const RigHold rig = rig_from_args(kSpaceName, projectDir, a);
    if (graphRel.empty()) graphRel = "anim/" + stem_of(rig.path) + "_locomotion" + kGraphSuffix;
    const double legs = leg_length(rig.rig);
    if (legs < 1e-3)
        fail("invalid_argument",
             std::string(kSpaceName) + ": '" + rig.path + "' has no legs (thigh, shin and foot bones) to walk with.",
             "Bake the model with the humanoid, bird or quadruped template (rig.create).");
    const bool quad = rig.rig.templateName == "quadruped";

    // The points asked for.
    struct Moving {
        const Gait* gait;
        double speed;
        std::size_t index;  // in `speeds`
    };
    std::vector<Moving> moving;
    bool idle = false;
    if (speeds.empty()) {
        idle = true;
        // A speed by leg length in the middle of each class: walk, jog, run (quadruped: walk, trot, gallop).
        const std::size_t classes = directions.empty() ? 3 : 1;
        const double probe[] = {1.0, 2.5, 5.0};
        for (std::size_t i = 0; i < classes; ++i) {
            const Gait& g = gait_for(quad, probe[i]);
            moving.push_back({&g, g.stride * g.cadence * legs, 0});
        }
    } else {
        for (const auto& [s, index] : speeds) {
            if (s == 0)
                idle = true;
            else
                moving.push_back({&gait_for(quad, s / legs), s, index});
        }
    }
    const std::size_t each = std::max<std::size_t>(1, directions.size());
    const std::size_t total = (idle ? 1 : 0) + moving.size() * each;
    if (total > std::size_t(kMaxBlendPoints))
        fail("invalid_argument",
             std::format("{}: {} speeds in {} directions are {} points; a blend holds {}.", kSpaceName, moving.size(),
                         each, total, kMaxBlendPoints),
             "Ask for fewer speeds or directions.");

    std::vector<Point> points;
    std::map<std::string, int> uses;
    const std::string prefix = "anim/" + stem_of(rig.path) + "_";
    if (idle) {
        Point p;
        p.name = "idle";
        points.push_back(std::move(p));
    }
    for (std::size_t i = 0; i < moving.size(); ++i) {
        const int n = ++uses[moving[i].gait->name];
        const std::string base = moving[i].gait->name + (n > 1 ? "_" + std::to_string(n) : std::string());
        for (std::size_t d = 0; d < each; ++d) {
            Point p;
            p.gait = moving[i].gait;
            p.asked = moving[i].speed;
            p.speedIndex = moving[i].index;
            p.askedDirection = directions.empty() ? 0.0 : directions[d];
            p.name = base + (directions.empty() ? std::string() : direction_suffix(p.askedDirection));
            points.push_back(std::move(p));
        }
    }

    // Make or measure every clip; nothing is written yet.
    std::vector<std::string> notes;
    for (Point& p : points) {
        p.path = prefix + p.name + kClipSuffix;
        std::error_code ec;
        const bool exists = stdfs::exists(project_file(projectDir, p.path), ec);
        if (exists && !overwrite) {
            const auto clip = read_clip(projectDir, p.path);
            p.reused = true;
            measure_clip(*clip, rig.rig, p.gait == nullptr, p.speed, p.direction);
            if (!clip->rig.empty() && clip->rig != rig.path)
                notes.push_back("'" + p.path + "' was made for " + clip->rig + ", and is used as it is.");
            if (std::fabs(p.speed - p.asked) > 0.05 * std::max(p.asked, 0.1) ||
                (p.gait && std::fabs(std::remainder(p.direction - p.askedDirection, 360.0)) > 1.0))
                notes.push_back(std::format("'{}' exists and is used as it is: it goes at {:.3f} units per second "
                                            "towards {:.0f} degrees, not at {:.3f} towards {:.0f} (overwrite: true "
                                            "makes it again).",
                                            p.path, p.speed, p.direction, p.asked, p.askedDirection));
            if (p.gait && clip->markers.empty() && anim3d_contact_markers(*clip, rig.skeleton.get()).empty())
                notes.push_back("'" + p.path +
                                "' has no markers or foot contacts, so it blends by normalized time: "
                                "anim3d.sync_markers adds them.");
            continue;
        }
        (void)project_write_file(projectDir, p.path);
        Anim3DClip clip;
        if (p.gait) {
            clip = generate_gait(rig.rig, p, legs, p.params);
        } else {
            p.params = Json::object();
            auto made = generate_anim3d(rig.rig, "idle", p.params);
            if (!made.ok()) fail("failed", std::string(kSpaceName) + ": " + made.error().message, made.error().hint);
            clip = std::move(*made);
        }
        clip.rig = rig.path;
        if (clip.templateName.empty()) clip.templateName = rig.rig.templateName;
        clip.markers = anim3d_contact_markers(clip, rig.skeleton.get());
        p.json = anim3d_to_json(clip);
        // Measured as a clip that is already there is, so the same call twice writes the same graph.
        const auto written = parse_clip_or_fail(p.json, p.path);
        measure_clip(*written, rig.rig, p.gait == nullptr, p.speed, p.direction);
    }

    // The graph, with the points where the clips really go.
    const bool planar = !directions.empty();
    if (!planar)
        std::stable_sort(points.begin(), points.end(),
                         [](const Point& x, const Point& y) { return x.speed < y.speed; });
    Json list = Json::array();
    for (const Point& p : points) {
        Json at = round_to(p.speed, 4);
        if (planar) {
            const float radians = float(p.direction * 3.14159265358979323846 / 180.0);
            // + 0.0 turns a negative zero into zero.
            at = Json::array({round_to(-p.speed * double(det::sin(radians)), 3) + 0.0,
                              round_to(p.speed * double(det::cos(radians)), 3) + 0.0});
        }
        list.push_back(obj({{"clip", p.name}, {"at", at}}));
    }
    Json blend = obj({{"type", planar ? "2d" : "1d"}, {"x", planar ? "moveX" : "speed"}});
    if (planar) {
        blend["y"] = "moveY";
        blend["space"] = "directional";
    }
    blend["sync"] = true;
    blend["points"] = list;
    const Json graph =
        obj({{"format", kAnimGraphFormat},
             {"params", planar ? Json::object({{"moveX", 0}, {"moveY", 0}}) : Json::object({{"speed", 0}})},
             {"states", Json::object({{"locomotion", Json::object({{"blend", blend}, {"loop", true}})}})}});
    if (const std::string error = first_graph_error(graph); !error.empty())
        fail("invalid_argument", std::string(kSpaceName) + ": the blend would not be valid, " + error,
             planar ? "Every clip needs its own place, and the places must not be all on one line: ask for a direction "
                      "to the side too (90, 270)."
                    : "Every clip needs its own speed: ask for speeds further apart, or overwrite: true.");
    const Json graphOld = graph_before(kSpaceName, projectDir, graphRel);
    if (!graphOld.is_null() && graphOld != graph && !overwrite)
        fail("exists", std::string(kSpaceName) + ": '" + graphRel + "' already exists and differs.",
             "Pass overwrite: true to replace it (the clips are then made again too), or give another `out`.");

    Json undos = Json::array();
    Json written = Json::array();
    Json done = Json::array();  // what take_back() needs, should a later file fail
    try {
        for (const Point& p : points) {
            if (p.reused) continue;
            const char* kind = p.gait ? p.gait->kind : "idle";
            const Json before = clip_before(projectDir, p.path);
            const Json recorded = made_clip_provenance(
                projectDir, "anim3d.generate",
                Json::object(
                    {{"rig", rig.path}, {"kind", kind}, {"params", p.params}, {"out", p.path}, {"markers", true}}),
                {rig.path}, "Generated from " + rig.path + ": " + kind + ".");
            done.push_back(obj({{"path", p.path}, {"before", before}}));
            const Json prevProv = write_clip_json(projectDir, p.path, p.json, recorded);
            done.back()["provenance"] = prevProv;
            undos.push_back(undo_restore(p.path, before, prevProv));
            written.push_back(p.path);
        }
        if (graphOld != graph) {
            write_graph_file(projectDir, graphRel, graph);
            undos.push_back(undo_restore(graphRel, graphOld, nullptr));
            written.push_back(graphRel);
        }
    } catch (const CommandError& error) {
        take_back(projectDir, done, error);
    }

    Json outPoints = Json::array();
    Json clips = Json::object();
    for (const Point& p : points) {
        Json j = obj({{"clip", p.name}, {"path", p.path}, {"speed", round_to(p.speed, 3)}, {"reused", p.reused}});
        if (planar) j["direction"] = round_to(p.direction, 1);
        outPoints.push_back(j);
        clips[p.name] = p.path;
    }
    Json r = obj({{"path", graphRel}, {"rig", rig.path}, {"type", planar ? "2d" : "1d"}, {"points", outPoints}});
    r["written"] = written;
    r["undos"] = undos;
    r["animator"] = obj({{"model", rig.path}, {"graph", graphRel}, {"clips", clips}});
    r["notes"] = string_list(notes);
    r["nextSteps"] = Json::array(
        {"Give the entity that shows " + rig.path + " the `animator` object as its Animator component.",
         planar ? std::string("From a script, self.entity.animator.set(\"moveX\", right) and set(\"moveY\", forward): "
                              "the entity's speed to its right and forward, in units per second.")
                : std::string("From a script, self.entity.animator.set(\"speed\", v): the speed the entity moves at."),
         "anim3d.preview {\"path\":\"" + points.back().path + "\"} draws one clip."});
    return r;
}

}  // namespace

void write_graph_file(const std::string& projectDir, const std::string& rel, const Json& graph) {
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), dump_json(graph), &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
    clear_anim_graph_cache();
}

void register_anim3d_marker_commands(CommandRegistry& registry, const std::string& projectDir) {
    const std::string kUndoNote = " The result carries `undo`: {command: \"anim3d.restore\", args} puts the file back "
                                  "as it was, which is how the editor undoes it.";
    const Json rigProp = path_property(
        "read", "The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative.");
    {
        CommandInfo info;
        info.name = kSyncName;
        info.category = "anim";
        info.readOnly = false;
        info.summary = "Find or set the sync markers (footL, footR: when each foot lands) that keep the clips of a "
                       "synced blend in step.";
        info.description =
            "Marks a 3D clip file, or one animation of a skinned .glb (`clip`). Without `markers` they come from the "
            "clip's foot contacts, or are detected from the motion when it has none (or with detect: true). Result: "
            "`markerList`, `source` (given, contacts, detected), `confidence` (high, medium, low) with `reasons`, "
            "`contactList`, `written`. Docs: docs/animation/ANIMATION_3D_BLEND.md." FA_COMMAND_DETAILS
            "Found markers replace only those of `limbs` (default [\"foot\"]: footL and footR; \"hand\" gives handL "
            "and handR) and keep the others; `markers` replaces the whole list ([] removes it, so the contacts stand "
            "for the feet again). Detection sees the feet and the fore legs of a quadruped, with `contactHeight`, "
            "`contactSpeed` and `minContactTime` as in anim3d.clean; when it finds nothing, nothing is written. A .glb "
            "is never edited: the result has `block`, the {\"markers\":{clip:[...]}} of a graph file, and with `graph` "
            "it is written into that file. dryRun: true only reports. Example: "
            "{\"path\":\"anim/hero_walk.anim.json\"}" +
            kUndoNote;
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"path"})},
             {"properties",
              obj({{"path",
                    path_property("read", "A 3D clip (.anim.json) or a skinned .glb with `clip`. Project-relative.")},
                   {"clip", str_prop("The name of the glTF animation (only with a .glb as `path`).")},
                   {"rig", rigProp},
                   {"markers",
                    Json::object({{"type", "array"},
                                  {"description", "Markers by hand, [{name, time in seconds}]; [] removes them."}})},
                   {"limbs", Json::object({{"type", "array"},
                                           {"items", Json::object({{"type", "string"}})},
                                           {"description", "Rig roles to mark (default [\"foot\"])."}})},
                   {"detect", bool_prop("Ignore the clip's contacts and find the plants in the motion.")},
                   {"contactHeight", num_prop("Model units from its lowest height within which a foot is on the ground "
                                              "(default 0.03).",
                                              0, 10)},
                   {"contactSpeed", num_prop("Fastest a planted foot may move relative to the ground, units per second "
                                             "(default 0.3).",
                                             0, 100)},
                   {"minContactTime",
                    num_prop("Seconds a foot must stay down to count as a contact (default 0.1).", 0, 60)},
                   {"graph", path_property("write", "With a .glb: the .animgraph.json that gets the markers.")},
                   {"dryRun", bool_prop("Report only, write nothing.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_sync_markers_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "anim3d.mirror";
        info.category = "anim";
        info.readOnly = false;
        info.summary = "Mirror a whole 3D clip left to right (bones, contacts, footL/footR markers, travel direction).";
        info.description =
            "Makes `out` (default: the clip itself) the mirror image of the clip `path`: tracks, contacts and event "
            "bones change side, rotations and translations are reflected, markers swap (footL <-> footR and other "
            "paired names) and `groundHeading` turns the other way. `rig` defaults to the clip's own. A separate `out` "
            "records a recipe, so assets.regenerate makes it again. anim3d.mirror_pose mirrors one pose instead. "
            "Example: {\"path\":\"anim/hero_strafe_left.anim.json\",\"out\":\"anim/hero_strafe_right.anim.json\"}" +
            kUndoNote;
        info.inputSchema =
            Json::object({{"type", "object"},
                          {"additionalProperties", false},
                          {"required", Json::array({"path"})},
                          {"properties", obj({{"path", path_property("read", "The 3D clip to mirror.")},
                                              {"rig", rigProp},
                                              {"out", path_property("write", "Where to write the mirrored clip.")},
                                              {"overwrite", bool_prop("Replace `out` if it exists.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_mirror_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kSpaceName;
        info.category = "anim";
        info.readOnly = false;
        info.summary = "Make a walk/jog/run (or eight-way strafe) blend for a rig: the clips, their sync markers and "
                       "the animation graph.";
        info.description =
            "For a humanoid, bird or quadruped rig: generates the clips that are missing "
            "(anim/<rig>_<name>.anim.json), with sync markers, and writes a .animgraph.json with one synced blend "
            "state `locomotion` whose points stand at the speed each clip really goes. Docs: "
            "docs/animation/ANIMATION_3D_BLEND.md." FA_COMMAND_DETAILS
            "Without `directions`: a 1d blend on the parameter `speed` with idle, walk, jog and run (quadruped: walk, "
            "trot, gallop). With `directions` (true = eight, or degrees: 0 forward, 90 left): a 2d directional blend "
            "on moveX (to the right) and moveY (forward), idle plus walk by default. `speeds` (units per second, 0 = "
            "idle) replaces the default speeds; each gets the gait that fits the length of the legs. A clip that "
            "exists is used as it is, and measured, unless overwrite: true. Result: {path, points, written, animator, "
            "undos (one anim3d.restore call per file written)}. Example: "
            "{\"rig\":\"assets/models/hero.rig.glb\",\"directions\":true}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"rig"})},
             {"properties",
              obj({{"rig", rigProp},
                   {"speeds", Json::object({{"type", "array"},
                                            {"items", Json::object({{"type", "number"}})},
                                            {"description", "Speeds in model units per second; 0 is the idle."}})},
                   {"directions", Json::object({{"type", Json::array({"boolean", "array"})},
                                                {"description", "true for eight directions, or a list of degrees."}})},
                   {"out", path_property("write", "The graph file (default anim/<rig>_locomotion.animgraph.json).")},
                   {"overwrite", bool_prop("Make the clips again and replace the graph.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_blend_space_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(
        registry, {{kSyncName, writes_project()}, {kMirrorName, writes_project()}, {kSpaceName, writes_project()}});
}

}  // namespace fa::assets_detail
