// More anim3d.* commands, in their own file so packages that add them do not edit assets_anim3d.cpp (helpers: assets_anim3d_internal.h).
// Here: anim3d.pose and anim3d.poses (the named poses of fa/scene/anim3d_poses.h).
#include <algorithm>
#include <array>
#include <cmath>
#include <set>

#include "assets_anim3d_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d_poses.h"
#include "fa/tooling/anim3d_tools.h"

namespace fa::assets_detail {

namespace {

const char* const kPoseCommand = "anim3d.pose";

Json anim3d_poses_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("anim3d.poses", a, "", {"rig"});
    const RigHold rig = rig_from_args("anim3d.poses", projectDir, a);
    Json list = Json::array();
    int available = 0;
    for (const Json& entry : named_pose_catalog()) {
        Json e = entry;
        const auto keys = named_pose_keys(rig.rig, entry["name"].get<std::string>(), PoseOptions{});
        e["available"] = keys.ok();
        if (keys.ok()) {
            ++available;
            Json bones = Json::array();
            std::set<std::string> seen;
            for (const NamedPoseKey& k : *keys)
                if (seen.insert(k.bone).second) bones.push_back(k.bone);
            e["bones"] = bones;
        } else {
            e["why"] = keys.error().message;
            if (!keys.error().hint.empty()) e["hint"] = keys.error().hint;
        }
        list.push_back(e);
    }
    return obj({{"rig", rig.path},
                {"template", rig.rig.templateName},
                {"available", available},
                {"poses", list},
                {"nextSteps",
                 Json::array({"anim3d.pose {\"path\":\"anim/x.anim.json\",\"pose\":\"<name>\",\"at\":0.5} keys one of "
                              "them into a clip."})}});
}

// Turns each euler angle of a rotation key by whole turns so it is the nearest to the same angle of the clip's closest key of the
// track (another time): a key at 350 degrees next to one at -10 would make the bone spin the long way round between them.
void unwrap_euler_to_neighbour(const Anim3DClip& clip, const std::string& bone, double at,
                               std::array<float, 4>& value) {
    if (clip.quat) return;
    const Anim3DTrack* track = nullptr;
    for (const Anim3DTrack& t : clip.tracks)
        if (t.bone == bone && t.channel == Anim3DChannel::Rotation) track = &t;
    if (!track) return;
    const ClipKey* near = nullptr;
    for (const ClipKey& k : track->keys) {
        if (std::fabs(double(k.t) - at) < 1e-6) continue;  // a key at this time is replaced
        if (!near || std::fabs(double(k.t) - at) < std::fabs(double(near->t) - at)) near = &k;
    }
    if (!near) return;
    for (int i = 0; i < 3; ++i)
        value[std::size_t(i)] += 360.0f * std::round((near->value[std::size_t(i)] - value[std::size_t(i)]) / 360.0f);
}

Json anim3d_pose_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kPoseCommand, a, "", {"path", "rig", "pose", "at", "side", "amount"});
    const std::string rel = clip_path_arg(kPoseCommand, a, "path");
    if (!a.contains("pose") || !a["pose"].is_string())
        fail("invalid_argument", "anim3d.pose: give `pose`, the name of a named pose.",
             "anim3d.poses {\"rig\":\"...\"} lists the poses this rig can be given. Example: \"pose\":\"arms_up\".");
    const std::string pose = a["pose"].get<std::string>();
    if (!a.contains("at") || !a["at"].is_number())
        fail("invalid_argument", "anim3d.pose: give `at`, the second of the clip to key the pose at.",
             "Example: \"at\":0.5.");
    std::string side = "l";
    if (a.contains("side") && !a["side"].is_null()) {
        const std::vector<std::string> names = {"l", "r"};
        if (!a["side"].is_string() ||
            std::find(names.begin(), names.end(), a["side"].get<std::string>()) == names.end())
            fail("invalid_argument", "anim3d.pose: `side` is " + describe_json_value(a["side"]) + ", not l or r.",
                 a["side"].is_string()
                     ? did_you_mean(a["side"].get<std::string>(), names)
                     : "l is the character's left, r its right; it matters for arm_up and arm_forward.");
        side = a["side"].get<std::string>();
    }
    const double amount = number_arg(kPoseCommand, a, "amount", 1.0, 0.0, 1.0,
                                     "0 keeps the current pose, 1 puts the named pose in full; between blends them.");
    const Json before = read_clip_json(projectDir, rel);
    const auto clip = parse_clip_or_fail(before, rel);
    const RigHold rig = rig_for_clip(kPoseCommand, projectDir, a, *clip);
    const double at = round_to(number_arg(kPoseCommand, a, "at", 0.0, 0.0, double(clip->duration),
                                          "Seconds into the clip, from 0 to its duration."),
                               4);

    // The keys of the pose: Euler rotations and translations, as the clip stores them
    std::vector<NamedPoseKey> keys;
    if (pose == "rest") {  // the rest value of every channel the clip animates
        for (const Anim3DTrack& t : clip->tracks) {
            if (rig.rig.find(t.bone) < 0 || t.channel == Anim3DChannel::Scale || t.channel == Anim3DChannel::Weights)
                continue;
            NamedPoseKey k;
            k.bone = t.bone;
            k.channel = t.channel;
            keys.push_back(k);
        }
        if (keys.empty())
            fail("invalid_argument", "anim3d.pose: the clip has no rotation or translation track to put back at rest.",
                 "Key some bones first (anim3d.set_keys), or use another pose: anim3d.poses lists them.");
    } else {
        PoseOptions options;
        options.mirror = side == "r";
        auto made = named_pose_keys(rig.rig, pose, options);
        if (!made.ok()) fail("invalid_argument", "anim3d.pose: " + made.error().message, made.error().hint);
        keys = *made;
    }

    // `amount` blends from the pose the clip has at `at`
    const SkeletonAsset& sk = *rig.rig.skeleton;
    Pose current = rig.rig.rest;
    if (amount < 1.0) sample_anim3d(*clip, bind_anim3d(*clip, sk), sk, float(at), current);
    Json doc = before;
    Json bones = Json::array();
    std::set<std::string> seen;
    for (const NamedPoseKey& k : keys) {
        const int node = rig.rig.find(k.bone);
        if (node < 0) continue;
        std::array<float, 4> value{k.value[0], k.value[1], k.value[2], 0.0f};
        int comps = 3;
        if (k.channel == Anim3DChannel::Rotation) {
            Quat target = Quat::from_euler_deg({k.value[0], k.value[1], k.value[2]});
            if (amount < 1.0) target = slerp(pose_delta_rotation(rig.rig, current, node), target, float(amount));
            value = rotation_key_value(*clip, target);
            unwrap_euler_to_neighbour(*clip, k.bone, at, value);
            comps = clip->quat ? 4 : 3;
        } else if (amount < 1.0) {
            const Vec3 now = current.translation[std::size_t(node)] - rig.rig.rest.translation[std::size_t(node)];
            const float nowv[3] = {now.x, now.y, now.z};
            for (std::size_t i = 0; i < 3; ++i) value[i] = lerp(nowv[i], value[i], float(amount));
        }
        put_key(doc, k.bone, k.channel, at, round_floats(value, comps), "");
        if (seen.insert(k.bone).second) bones.push_back(k.bone);
    }
    Json r = commit_clip(
        projectDir, rel, before, doc,
        obj({{"pose", pose}, {"at", at}, {"amount", round_to(amount, 4)}, {"keys", keys.size()}, {"bones", bones}}));
    r["nextSteps"] =
        Json::array({"anim3d.preview {\"path\":\"" + rel +
                     "\"} draws the clip; key another pose at a later time, the clip blends between them."});
    return r;
}

}  // namespace

void register_anim3d_extra_commands(CommandRegistry& registry, const std::string& projectDir) {
    register_anim3d_clean_command(registry, projectDir);
    register_anim3d_motion_db_commands(registry, projectDir);
    register_anim3d_marker_commands(registry, projectDir);
    register_anim3d_additive_commands(registry, projectDir);
    const std::string kUndoNote = " The result carries `undo`: {command: \"anim3d.restore\", args} puts the whole clip "
                                  "file back as it was, which "
                                  "is how the editor undoes it.";
    const Json rigProp = path_property(
        "read", "The baked rig: a .rig.glb written by rig.bake, or the .rig.json that bakes it. Project-relative.");
    {
        CommandInfo info;
        info.name = "anim3d.poses";
        info.category = "anim";
        info.readOnly = true;
        info.summary =
            "List the named poses (head_down, arms_up, crouch, wings_open...) and which of them a rig can be given.";
        info.description = "For each pose of the catalog: its doc, the rig templates it is made for, whether it takes "
                           "a `side`, and for "
                           "this rig `available` with the bones it keys, or `why` it cannot be made (a missing bone, "
                           "another template) and a `hint` with the poses it can be given. "
                           "Nothing is written. Key one into a clip with anim3d.pose. Example: "
                           "{\"rig\":\"assets/models/hero.rig.glb\"}";
        info.inputSchema = Json::object({{"type", "object"},
                                         {"additionalProperties", false},
                                         {"required", Json::array({"rig"})},
                                         {"properties", obj({{"rig", rigProp}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_poses_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kPoseCommand;
        info.category = "anim";
        info.readOnly = false;  // it writes the clip and its record in assets.json
        info.summary = "Key a named pose (head_down, arms_up, crouch, wings_open...) into a 3D clip at a time.";
        info.description =
            "Makes the pose from the rig's own proportions and keys the bones it touches at `at` (rotations, and the "
            "root's translation for a crouch); other bones and other times are left alone. `side` (l default, or r) "
            "picks the arm of the one-sided poses. `amount` (0..1, default 1) blends from the pose the clip has at "
            "`at` towards the named one. The pose `rest` puts back every channel the clip animates. `rig` defaults to "
            "the clip's own. An unknown pose or one the rig's template cannot do is refused with the poses it can; "
            "anim3d.poses lists them. Result: the clip summary plus {pose, at, amount, keys, bones, undo}. "
            "Example: {\"path\":\"anim/hero_wave.anim.json\",\"pose\":\"arm_up\",\"at\":0.4,\"side\":\"r\"}" +
            kUndoNote;
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"path", "pose", "at"})},
             {"properties",
              obj({{"path", path_property("write", "The 3D clip file, project-relative, ending in .anim.json.")},
                   {"rig", rigProp},
                   {"pose", str_prop("The pose name: see anim3d.poses.")},
                   {"at", num_prop("Seconds into the clip where the pose is keyed.", 0, 3600)},
                   {"side", Json::object({{"type", "string"},
                                          {"enum", Json::array({"l", "r"})},
                                          {"description", "Which arm the one-sided poses use (default l)."}})},
                   {"amount", num_prop("Blend from the clip's current pose, 0 to 1 (default 1).", 0, 1)}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_pose_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"anim3d.poses", reads()}, {"anim3d.pose", writes_project()}});
}

}  // namespace fa::assets_detail
