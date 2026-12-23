// More anim3d.* commands, in their own file so packages that add them do not edit assets_anim3d.cpp (helpers: assets_anim3d_internal.h).
#include <algorithm>
#include <cmath>
#include <format>
#include <optional>

#include "assets_anim3d_internal.h"
#include "assets_shots.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/anim3d_gltf.h"
#include "fa/scene/skeleton.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

// ---- anim3d.clean ---------------------------------------------------------------------------------------------------------------------

Json clean_report_json(const CleanReport& r) {
    Json j = obj({{"keysBefore", r.keysBefore},
                  {"keysAfter", r.keysAfter},
                  {"maxRotationError", round_to(r.maxRotationError, 3)},
                  {"footSkateBefore", round_to(r.footSkateBefore, 3)},
                  {"footSkateAfter", round_to(r.footSkateAfter, 3)},
                  {"worstSlideBefore", round_to(r.worstSlideBefore, 3)},
                  {"worstSlideAfter", round_to(r.worstSlideAfter, 3)},
                  {"groundSpeed", round_to(r.groundSpeed, 4)}});
    Json feet = Json::array();
    for (const CleanReport::FootContacts& f : r.feet) feet.push_back(obj({{"bone", f.bone}, {"contacts", f.contacts}}));
    j["feet"] = feet;
    Json tracks = Json::array();
    for (const CleanTrackReport& t : r.tracks)
        tracks.push_back(obj({{"bone", t.bone},
                              {"channel", t.channel},
                              {"keysBefore", t.keysBefore},
                              {"keysAfter", t.keysAfter},
                              {"maxError", round_to(t.maxError, 3)}}));
    j["tracks"] = tracks;
    j["notes"] = string_list(r.notes);
    return j;
}

// The part of a clip name that is safe in a file name: UTF-8 bytes (accents, Japanese...) stay as they are, every other ASCII
// character than letters, digits, `_` and `-` becomes `_` (so "walk 1" and "walk_1" share a file name: pass `out` to tell them apart).
std::string file_part(const std::string& name) {
    std::string out;
    for (char c : name) {
        const auto u = static_cast<unsigned char>(c);
        const bool ok = u >= 0x80 || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') ||
                        c == '_' || c == '-';
        out.push_back(ok ? c : '_');
    }
    return out.empty() ? std::string("clip") : out;
}

// Two sheets, one above the other (same width: same frames, cell and yaws).
Image stack_sheets(const Image& top, const Image& bottom) {
    Image out;
    out.width = std::max(top.width, bottom.width);
    out.height = top.height + bottom.height;
    out.rgba.assign(std::size_t(out.width) * std::size_t(out.height) * 4, 255);
    auto blit = [&](const Image& src, int y0) {
        for (int y = 0; y < src.height; ++y)
            std::copy_n(src.rgba.data() + std::size_t(y) * std::size_t(src.width) * 4, std::size_t(src.width) * 4,
                        out.rgba.data() + std::size_t(y0 + y) * std::size_t(out.width) * 4);
    };
    blit(top, 0);
    blit(bottom, top.height);
    return out;
}

float float_arg(const Json& a, const char* key, double def, double lo, double hi, const char* hint) {
    return float(number_arg("anim3d.clean", a, key, def, lo, hi, hint));
}

Json anim3d_clean_command(const std::string& projectDir, const Json& a) {
    constexpr const char* kName = "anim3d.clean";
    check_arg_keys(kName, a, "",
                   {"path",
                    "clip",
                    "rig",
                    "out",
                    "jitter",
                    "lockFeet",
                    "rootOverFeet",
                    "detectContacts",
                    "mergeContacts",
                    "errorBudget",
                    "translationBudget",
                    "fps",
                    "contactHeight",
                    "contactSpeed",
                    "minContactTime",
                    "blendFrames",
                    "supportMargin",
                    "frames",
                    "cell",
                    "yaw",
                    "previewOut",
                    "overwrite"});
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        fail("invalid_argument", std::string(kName) + ": give `path`, the clip to clean.",
             "A 3D clip (\"anim/hero_walk.anim.json\"), or a .glb with `clip` naming one of its animations.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty())
        fail("invalid_argument",
             std::string(kName) + ": `path` '" + a["path"].get<std::string>() + "' is not a path inside the project.",
             kClipHint);
    const std::string rel = *norm;
    const std::string lower = to_lower(rel);
    const bool isClip = ends_with(lower, kClipSuffix);
    const bool isGltf = ends_with(lower, ".glb") || ends_with(lower, ".gltf");
    if (!isClip && !isGltf)
        fail("invalid_argument", std::string(kName) + ": `path` '" + rel + "' is neither a .anim.json clip nor a .glb.",
             "Give a 3D clip file, or a skinned .glb with `clip` (the name of one of its animations).");
    std::string clipName;
    if (a.contains("clip") && !a["clip"].is_null()) {
        if (!a["clip"].is_string() || a["clip"].get<std::string>().empty())
            fail("invalid_argument", std::string(kName) + ": `clip` must be the name of an animation of the .glb.",
                 "Example: \"clip\":\"Walk\".");
        clipName = a["clip"].get<std::string>();
    }
    if (isClip && !clipName.empty())
        fail("invalid_argument", std::string(kName) + ": `clip` names a glTF animation, but `path` is a clip file.",
             "Leave `clip` out for a .anim.json, or give the .glb as `path`.");
    if (isGltf && clipName.empty())
        fail("invalid_argument", std::string(kName) + ": `path` is a .glb, so give `clip`, the animation to clean.",
             "The animations are listed by anim3d.info on the .glb's rig; a wrong name lists them. Example: "
             "{\"path\":\"assets/models/hero.glb\",\"clip\":\"Walk\"}.");

    CleanOptions o;
    o.jitter = float_arg(a, "jitter", 0.0, 0.0, 1.0, "0 = no smoothing, 1 = a Gaussian of 3 frames.");
    o.lockFeet = tooling_detail::arg_bool(a, "lockFeet", false);
    o.rootOverFeet = tooling_detail::arg_bool(a, "rootOverFeet", false);
    o.detectContacts = tooling_detail::arg_bool(a, "detectContacts", false);
    o.mergeContacts = tooling_detail::arg_bool(a, "mergeContacts", true);
    o.errorBudget = float_arg(a, "errorBudget", o.errorBudget, 0.0, 45.0, "Degrees a rotation may differ.");
    o.translationBudget = float_arg(a, "translationBudget", o.translationBudget, 0.0, 10.0, "Model units.");
    o.fps = float_arg(a, "fps", o.fps, 4.0, 120.0, "Frames per second of the work grid.");
    o.contactHeight = float_arg(a, "contactHeight", o.contactHeight, 0.0, 10.0, "Model units.");
    o.contactSpeed = float_arg(a, "contactSpeed", o.contactSpeed, 0.0, 100.0, "Model units per second.");
    o.minContactTime = float_arg(a, "minContactTime", o.minContactTime, 0.0, 60.0, "Seconds.");
    o.blendFrames = int(number_arg(kName, a, "blendFrames", o.blendFrames, 0, 60, "Frames, 0 to 60."));
    o.supportMargin = float_arg(a, "supportMargin", o.supportMargin, 0.0, 10.0, "Model units.");
    if (o.lockFeet && !o.detectContacts && isGltf)
        fail("invalid_argument",
             std::string(kName) + ": a glTF animation has no foot contacts, so `lockFeet` needs "
                                  "`detectContacts`: true.",
             "Add \"detectContacts\":true: the contacts are found from the motion and written into the clip.");
    const int frames = int(number_arg(kName, a, "frames", 6, 2, 12, "Poses per row of the before/after sheet."));
    const int cell = int(number_arg(kName, a, "cell", 128, 96, 320, "Pixels per side of each pose."));
    const double yaw = number_arg(kName, a, "yaw", -70, -360, 360, "The side to look from, in degrees.");

    // The output path is judged before any work.
    std::string out;
    if (a.contains("out") && !a["out"].is_null()) {
        out = clip_path_arg(kName, a, "out");
    } else if (isGltf) {
        out = "anim/" + stem_of(rel) + "_" + file_part(clipName) + kClipSuffix;
    } else {
        out = rel.substr(0, rel.size() - std::string_view(kClipSuffix).size()) + "_clean" + kClipSuffix;
    }
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    check_can_write(kName, projectDir, out, overwrite);
    std::string previewRel;
    stdfs::path previewFile;
    if (a.contains("previewOut") && !a["previewOut"].is_null()) {
        if (!a["previewOut"].is_string() || to_lower(fs::extension(a["previewOut"].get<std::string>())) != ".png")
            fail("invalid_argument",
                 std::string(kName) + ": `previewOut` must be a project-relative path ending in .png.",
                 "Example: \"docs/review/walk_clean.png\". Leave it out to get a temporary picture.");
        previewFile = caller_output_file(projectDir, a["previewOut"].get<std::string>(), kName);
        previewRel = output_spelling(a["previewOut"].get<std::string>());
        std::error_code ec;
        if (!overwrite && stdfs::exists(previewFile, ec))
            fail("exists", std::string(kName) + ": '" + previewRel + "' already exists.",
                 "Pass overwrite: true to replace it, or choose another path.");
    }

    // The source clip and its rig.
    std::shared_ptr<const Anim3DClip> source;
    RigHold rig;
    std::vector<std::string> importNotes;
    std::vector<std::string> skippedNodes;
    if (isClip) {
        source = read_clip(projectDir, rel);
        rig = rig_for_clip(kName, projectDir, a, *source);
    } else {
        const bool hasRig = a.contains("rig") && a["rig"].is_string() && !a["rig"].get<std::string>().empty();
        rig = load_rig_arg(kName, projectDir, hasRig ? a["rig"].get<std::string>() : rel, hasRig ? "rig" : "path");
        // The animation is read from the .glb in `path`, whatever rig it is carried onto.
        std::shared_ptr<const SkeletonAsset> sourceSkeleton;
        if (!hasRig || rig.path == rel) {
            sourceSkeleton = rig.skeleton;
        } else {
            std::error_code ec;
            if (!stdfs::exists(project_file(projectDir, rel), ec))
                fail("not_found", std::string(kName) + ": '" + rel + "' does not exist.",
                     "Give the .glb that holds the animation as `path`.");
            ProjectRootGuard root(projectDir);
            auto sk = load_skeleton(rel, assets_detail::project_import_limits_or_default(projectDir));
            if (!sk.ok()) fail("invalid_document", std::string(kName) + ": " + sk.error().message, sk.error().hint);
            sourceSkeleton = *sk;
        }
        auto made = anim3d_from_gltf(*sourceSkeleton, rig.rig, clipName);
        if (!made.ok()) fail("invalid_argument", std::string(kName) + ": " + made.error().message, made.error().hint);
        made->clip.rig = rig.path;
        importNotes = made->notes;
        skippedNodes = made->skippedNodes;
        source = std::make_shared<const Anim3DClip>(std::move(made->clip));
    }

    auto cleaned = clean_anim3d(*source, rig.rig, o);
    if (!cleaned.ok()) {
        // clean_anim3d points at /options/<name>; the arguments of this command are at the root.
        auto at_root = [](std::string text) {
            for (std::size_t at; (at = text.find("/options/")) != std::string::npos;) text.erase(at, 8);
            return text;
        };
        fail("failed", std::string(kName) + ": " + at_root(cleaned.error().message), at_root(cleaned.error().hint));
    }
    CleanResult result = std::move(*cleaned);
    result.clip.rig = rig.path;
    if (result.clip.templateName.empty()) result.clip.templateName = rig.rig.templateName;
    const Json json = anim3d_to_json(result.clip);
    parse_clip_or_fail(json, out);  // what was made reads back
    const Json before = clip_before(projectDir, out);
    // The before/after filmstrip: the source above, the cleaned clip below, same times and side.
    Json steps = Json::array();
    std::string pictureSkipped;
    stdfs::path imageFile;
    bool temporary = true;
    std::optional<Image> sheet;
    std::vector<float> times;
    try {
        const std::shared_ptr<Anim3DRigModel> model = rig_model_arg(kName, projectDir, rig.path, "rig");
        const std::vector<double> yaws{yaw};
        std::optional<Pose> under;  // both are drawn over the reference of an additive clip
        if (source->is_additive()) under = anim3d_reference_pose(projectDir, *model, *source);
        const Pose* over = under ? &*under : nullptr;
        const Anim3DFilmstrip top =
            draw_anim3d_filmstrip(*model, *source, "before: " + rel, frames, yaws, cell, 10, nullptr, over);
        const Anim3DFilmstrip bottom =
            draw_anim3d_filmstrip(*model, result.clip, "after: " + out, frames, yaws, cell, 10, nullptr, over);
        sheet = stack_sheets(top.image, bottom.image);
        times = bottom.times;
    } catch (const CommandError& e) {
        pictureSkipped = e.what();
        steps.push_back("No before/after picture: " + std::string(e.what()));
    }
    if (sheet) {
        if (!previewRel.empty()) {
            const std::vector<std::uint8_t> png = encode_png(*sheet);
            std::string err;
            if (!tooling_detail::write_file(
                    previewFile, std::string_view(reinterpret_cast<const char*>(png.data()), png.size()), &err))
                fail("failed", err);
            imageFile = previewFile;
            temporary = false;
        } else {
            imageFile = write_temporary_picture(projectDir, *sheet, "anim3d");
        }
    }
    // (a failure to write the PNG stops here, before anything of the clip is written)
    Json recipeSet = Json::object({{"path", recipe_path(rel)}, {"out", out}});
    std::vector<std::string> inputs{recipe_path(rel)};
    if (isGltf) {
        recipeSet["rig"] =
            rig.path;  // a glb is its own rig unless `rig` says otherwise; fixed here so the recipe is explicit
        if (rig.path != rel) inputs.push_back(rig.path);  // another rig: a change to it remakes the clip too
    } else if (rig.path != rel) {
        recipeSet["rig"] = rig.path;
        inputs.push_back(rig.path);
    }
    const Json recorded = made_clip_provenance(
        projectDir, "anim3d.clean",
        recipe_args(a, {{"path", recipeSet["path"]},
                        {"out", recipeSet["out"]},
                        {"rig", recipeSet.contains("rig") ? recipeSet["rig"] : Json()},
                        {"previewOut", Json()},  // a picture of one run: regenerate neither draws nor overwrites it
                        {"frames", Json()},
                        {"cell", Json()},
                        {"yaw", Json()}}),
        inputs, "Cleaned from " + rel + (isGltf ? " (animation " + clipName + ")" : std::string()) + ".");
    const Json prevProv = write_clip_json(projectDir, out, json, recorded);

    Json r = clip_summary(result.clip);
    r["path"] = out;
    r["undo"] = undo_restore(out, before, prevProv);
    r["source"] = rel;
    if (isGltf) r["animation"] = clipName;
    r["rig"] = rig.path;
    r["report"] = clean_report_json(result.report);
    r["notes"] = string_list(importNotes);
    if (!skippedNodes.empty()) r["skippedNodes"] = string_list(skippedNodes);

    if (sheet) {
        if (!previewRel.empty()) r["written"] = previewRel;
        r["$image"] = image_member(imageFile, temporary);
        Json timeList = Json::array();
        for (float t : times) timeList.push_back(round_to(t, 4));
        r["picture"] = obj({{"width", sheet->width}, {"height", sheet->height}, {"times", timeList}, {"yaw", yaw}});
        steps.push_back(
            "The sheet has two rows at the same times: the source (before) above, the cleaned clip (after) below.");
    } else if (!pictureSkipped.empty()) {
        r["pictureSkipped"] = pictureSkipped;
    }
    steps.push_back("anim3d.preview {\"path\":\"" + out + "\",\"rig\":\"" + rig.path +
                    "\"} draws the result from other sides.");
    if (!result.clip.contacts.empty() && !o.lockFeet)
        steps.push_back("The clip has foot contacts: `lockFeet: true` holds each planted foot still on the ground.");
    r["nextSteps"] = steps;
    return r;
}

}  // namespace

void register_anim3d_clean_command(CommandRegistry& registry, const std::string& projectDir) {
    const std::string kUndoNote =
        " The result carries `undo`: {command: \"anim3d.restore\", args} puts the whole clip file back as it was (or "
        "deletes a file this call created), which is how the editor undoes it.";
    {
        CommandInfo info;
        info.name = "anim3d.clean";
        info.category = "anim";
        info.readOnly = false;
        info.summary =
            "Clean a 3D clip (an imported glTF animation or any .anim.json): smooth jitter, find and plant the "
            "feet, keep the root over them, drop keys within an error budget; returns a before/after filmstrip.";
        info.description =
            "Writes a new `factoria.anim3d/1` clip and leaves the source alone. `path` is a 3D .anim.json, or a "
            "skinned .glb with `clip` naming one of its glTF animations; `rig` defaults to the clip's own rig, or the "
            ".glb itself. Result: `report` (keys before and after, rotation error, foot skate before and after, "
            "contacts) and `$image`, a before/after sheet (source above, cleaned below; `previewOut` keeps it as a "
            "PNG). Refuses to replace a file unless `overwrite`. Deterministic. Steps, options and example: "
            "docs/animation/ANIMATION_3D.md, \"Cleaning an imported clip\"." FA_COMMAND_DETAILS
            "Steps, in order: `jitter` smooths every track; `detectContacts` finds when each foot stands "
            "(`contactHeight`, "
            "`contactSpeed`, `minContactTime`) and writes the contacts; `lockFeet` holds each planted foot where it "
            "landed with the two-bone solver, blended over `blendFrames`; `rootOverFeet` (needs `lockFeet`) pulls the "
            "root back over the planted feet (`supportMargin`); then keys are removed while rotations stay within "
            "`errorBudget` degrees and translations and scales within `translationBudget` units. A glTF animation "
            "has no contacts, so `lockFeet` needs `detectContacts` there. `out` defaults to `<stem>_clean.anim.json` "
            "beside the clip, or `anim/<glb name>_<clip>.anim.json` for a .glb; the recipe is recorded, so "
            "assets.regenerate makes it again. Example: {\"path\":\"assets/models/hero.glb\",\"clip\":\"Walk\","
            "\"jitter\":0.4,\"detectContacts\":true,\"lockFeet\":true}" +
            kUndoNote;
        const Json optNum = Json::object({{"type", "number"}});
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"required", Json::array({"path"})},
             {"properties",
              obj({{"path",
                    path_property("read", "A 3D clip (.anim.json) or a skinned .glb with `clip`. Project-relative.")},
                   {"clip", str_prop("The name of the glTF animation to clean (only with a .glb as `path`).")},
                   {"rig",
                    path_property("read", "The baked rig or skinned .glb whose bones the clip drives (default: the rig "
                                          "recorded in the clip, or the .glb itself).")},
                   {"out", path_property("write", "Where to write the cleaned clip (ending in .anim.json).")},
                   {"jitter",
                    num_prop("Smoothing strength from 0 (none, default) to 1 (a Gaussian of 3 frames).", 0, 1)},
                   {"lockFeet",
                    bool_prop("Hold each foot still on the ground while its contact lasts (needs contacts).")},
                   {"rootOverFeet", bool_prop("Keep the root over the planted feet (needs lockFeet).")},
                   {"detectContacts",
                    bool_prop("Find the foot contacts from the motion and write them into the clip.")},
                   {"mergeContacts",
                    bool_prop("With detectContacts: keep the contacts the clip already has too (default true).")},
                   {"errorBudget", num_prop("Degrees a rotation may differ after key reduction (default 0.5).", 0, 45)},
                   {"translationBudget",
                    num_prop("Model units a translation or scale may differ after key reduction (default 0.002).", 0,
                             10)},
                   {"fps", num_prop("Frames per second of the work grid (default 30).", 4, 120)},
                   {"contactHeight", num_prop("Model units from its lowest height within which a foot is on the ground "
                                              "(default 0.03).",
                                              0, 10)},
                   {"contactSpeed", num_prop("Fastest a planted foot may move relative to the ground, units per second "
                                             "(default 0.3).",
                                             0, 100)},
                   {"minContactTime",
                    num_prop("Seconds a foot must stay down to count as a contact (default 0.1).", 0, 60)},
                   {"blendFrames", num_prop("Frames a foot lock takes to blend in and out (default 3).", 0, 60)},
                   {"supportMargin",
                    num_prop("Units the root may stray from the box around the planted feet (default 0.4).", 0, 10)},
                   {"frames", num_prop("Poses per row of the before/after sheet, 2 to 12 (default 6).", 2, 12)},
                   {"cell", num_prop("Pixels per side of each pose (default 128).", 96, 320)},
                   {"yaw",
                    num_prop("The side to look from in degrees: 0 the front, 90 the character's left, -90 its right "
                             "(default -70).",
                             -360, 360)},
                   {"previewOut",
                    path_property("write", "Keep the before/after sheet as a PNG at this project-relative path.")},
                   {"overwrite", bool_prop("Replace the files at `out` and `previewOut` if they exist.")}})}});
        registry.add(info, [projectDir](const Json& args) {
            return anim3d_clean_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"anim3d.clean", writes_project()}});
}

}  // namespace fa::assets_detail
