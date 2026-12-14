// rig2d.split (docs/animation/ANIMATION_2D.md): one flat picture of a character, cut into parts at the joints the caller marks,
// each part extended under its neighbours (image_extend.h), written as PNGs next to the prefab, then built into a rig by
// build_rig2d like rig2d.create does.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "image_edit.h"
#include "image_extend.h"
#include "rig2d_internal.h"
#include "util.h"

namespace fa::assets_detail {
namespace {

constexpr const char* kCommand = "rig2d.split";
constexpr const char* kPrefabSuffix = ".prefab.json";

bool ends_with(const std::string& s, const std::string& suffix) {
    return s.size() >= suffix.size() && s.compare(s.size() - suffix.size(), suffix.size(), suffix) == 0;
}

}  // namespace

Json rig2d_split(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"image", "joints", "template", "out", "name", "extend", "ik", "springs", "puppet", "skin",
                    "pixelArt", "overwrite"});
    for (const char* key : {"image", "joints", "out"})
        if (!a.contains(key))
            arg_error(kCommand, std::string("/") + key, "is required",
                      "Pass image (the picture), joints ([{name, x, y}]) and out (the prefab to write).");
    for (const char* key : {"image", "out"})
        if (!a[key].is_string())
            arg_error(kCommand, std::string("/") + key, "must be a string, got " + describe_json_value(a[key]),
                      "Write a project-relative path.");
    const std::string imagePath = a["image"].get<std::string>(), out = a["out"].get<std::string>();
    if (!ends_with(out, kPrefabSuffix))
        arg_error(kCommand, "/out", "'" + out + "' does not end in " + kPrefabSuffix,
                  "Name the prefab like prefabs/hero.prefab.json; the part PNGs go in prefabs/hero.parts/.");
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    if (a.contains("extend") &&
        (!a["extend"].is_number() || a["extend"].get<double>() < 0 || a["extend"].get<double>() > 64 ||
         a["extend"].get<double>() != std::floor(a["extend"].get<double>())))
        arg_error(kCommand, "/extend", "must be a whole number from 0 to 64, got " + describe_json_value(a["extend"]),
                  "Leave it out for 4% of the figure's height.");
    if (a.contains("name") && !a["name"].is_string())
        arg_error(kCommand, "/name", "must be a string, got " + describe_json_value(a["name"]),
                  "Write the root's name.");
    for (const char* key : {"ik", "springs", "puppet", "skin", "pixelArt", "overwrite"})
        if (a.contains(key) && !a[key].is_boolean())
            arg_error(kCommand, std::string("/") + key, "must be true or false, got " + describe_json_value(a[key]),
                      "Write true or false.");
    if (!a["joints"].is_array() || a["joints"].size() == 0)
        arg_error(kCommand, "/joints", "must be a list of {name, x, y}, got " + describe_json_value(a["joints"]),
                  "Mark the joints of the figure: [{\"name\":\"head\",\"x\":120,\"y\":40}, ...]; rig2d.templates lists "
                  "the names.");

    // The template: given, or the one the joint names fit best.
    std::vector<std::string> jointNames;
    for (std::size_t i = 0; i < a["joints"].size(); ++i) {
        const Json& j = a["joints"][i];
        const std::string at = "/joints/" + std::to_string(i);
        if (!j.is_object())
            arg_error(kCommand, at, "must be {name, x, y}, got " + describe_json_value(j),
                      "Write {\"name\":\"head\",\"x\":120,\"y\":40}.");
        check_arg_keys(kCommand, j, at, {"name", "x", "y"});
        if (!j.contains("name") || !j["name"].is_string())
            arg_error(kCommand, at + "/name", "must be the name of a bone of the template",
                      "rig2d.templates lists them.");
        jointNames.push_back(j["name"].get<std::string>());
    }
    const Rig2DTemplate* tmpl = nullptr;
    if (a.contains("template") && !a["template"].is_null()) {
        if (!a["template"].is_string())
            arg_error(kCommand, "/template", "must be a string, got " + describe_json_value(a["template"]),
                      "Write one of the ids rig2d.templates {} lists.");
        const std::string id = a["template"].get<std::string>();
        tmpl = find_rig2d_template(id);
        if (!tmpl)
            arg_error(kCommand, "/template", "there is no 2D rig template '" + id + "'",
                      did_you_mean(id, rig2d_template_ids()));
    } else {
        const std::optional<std::string> id = detect_rig2d_template(jointNames);
        if (!id)
            arg_error(kCommand, "/joints", "the joint names fit no template",
                      "Name each joint after a bone of a template (rig2d.templates lists them) or pass `template`.");
        tmpl = find_rig2d_template(*id);
    }

    // Joints against the template.
    std::vector<std::string> boneNames;
    for (const Rig2DBoneDef& b : tmpl->bones) boneNames.push_back(b.name);
    struct Joint {
        double x = 0, y = 0;
        std::size_t at = 0;
    };
    std::map<int, Joint> byBone;  // template bone index -> joint
    for (std::size_t i = 0; i < a["joints"].size(); ++i) {
        const Json& j = a["joints"][i];
        const std::string at = "/joints/" + std::to_string(i);
        const int bi = tmpl->index(jointNames[i]);
        if (bi < 0)
            arg_error(kCommand, at + "/name",
                      "'" + jointNames[i] + "' is not a bone of the '" + tmpl->id + "' template",
                      did_you_mean(jointNames[i], boneNames));
        for (const char* axis : {"x", "y"})
            if (!j.contains(axis) || !j[axis].is_number() || !std::isfinite(j[axis].get<double>()))
                arg_error(kCommand, at + "/" + axis, "must be a number (pixels of the picture, y down)",
                          "Write the joint's position in the picture's pixels.");
        if (byBone.count(bi))
            arg_error(kCommand, at + "/name",
                      "'" + jointNames[i] + "' is marked twice (also at /joints/" + std::to_string(byBone[bi].at) + ")",
                      "Mark each joint once.");
        byBone[bi] = {j["x"].get<double>(), j["y"].get<double>(), i};
    }
    std::vector<std::string> missing;
    for (std::size_t i = 0; i < tmpl->bones.size(); ++i)
        if (!tmpl->bones[i].optional && !byBone.count(static_cast<int>(i))) missing.push_back(tmpl->bones[i].name);
    if (!missing.empty()) {
        std::string list;
        for (const std::string& m : missing) list += (list.empty() ? "" : ", ") + m;
        arg_error(kCommand, "/joints", "the '" + tmpl->id + "' template also needs the joints " + list,
                  "Add them to `joints` (rig2d.templates {\"template\":\"" + tmpl->id +
                      "\"} says where each sits on a figure), or pick a template with fewer bones.");
    }

    // Where the files go, before any pixel is read or written.
    const std::string stem = out.substr(0, out.size() - std::string(kPrefabSuffix).size());
    const stdfs::path outPath =
        project_write_file(projectDir, out);                   // refuses a path outside the project or in .git first
    std::vector<std::pair<std::string, stdfs::path>> targets;  // project-relative path, absolute
    for (const auto& [bi, joint] : byBone) {
        (void)joint;
        const std::string rel = stem + ".parts/" + tmpl->bones[bi].name + ".png";
        targets.emplace_back(rel, project_write_file(projectDir, rel));
    }
    if (!overwrite) {
        std::error_code ec;
        if (stdfs::exists(outPath, ec))
            fail("exists", "The prefab '" + out + "' is already there.",
                 "Pass overwrite: true to replace it and its parts, or choose another `out`.");
    }
    if (!overwrite)
        for (const auto& [rel, path] : targets) {
            std::error_code ec;
            if (stdfs::exists(path, ec))
                fail("exists", "The part '" + rel + "' is already there.",
                     "Pass overwrite: true to replace the parts, or choose another `out`.");
        }

    const ImportLimits limits = project_import_limits(projectDir);
    Result<Image> picture = imgedit::read_project_picture(projectDir, imagePath, limits);
    if (!picture.ok()) fail("invalid_argument", picture.error().message, picture.error().hint);
    const Image& img = *picture;
    for (const auto& [bi, joint] : byBone)
        if (joint.x < 0 || joint.y < 0 || joint.x > img.width || joint.y > img.height)
            arg_error(kCommand, "/joints/" + std::to_string(joint.at),
                      "the joint '" + tmpl->bones[bi].name + "' (" + std::format("{}", joint.x) + ", " +
                          std::format("{}", joint.y) + ") is outside the picture (" + std::to_string(img.width) +
                          " x " + std::to_string(img.height) + ")",
                      "Give x from 0 to the picture's width and y from 0 to its height, in pixels, y down.");

    // The bones with a joint, each with its nearest ancestor that has one as parent.
    std::vector<SplitBone> bones;
    std::vector<int> templateIndex, splitIndexOf(tmpl->bones.size(), -1);
    for (const auto& [bi, joint] : byBone) {
        splitIndexOf[bi] = static_cast<int>(bones.size());
        templateIndex.push_back(bi);
        SplitBone b;
        b.name = tmpl->bones[bi].name;
        b.x = joint.x;
        b.y = joint.y;
        bones.push_back(b);
    }
    for (std::size_t k = 0; k < bones.size(); ++k) {
        std::string parent = tmpl->bones[templateIndex[k]].parent;
        while (!parent.empty()) {
            const int pi = tmpl->index(parent);
            if (pi >= 0 && splitIndexOf[pi] >= 0) {
                bones[k].parent = splitIndexOf[pi];
                break;
            }
            parent = pi >= 0 ? tmpl->bones[pi].parent : std::string();
        }
    }

    const SplitResult split =
        split_image(img, bones, a.contains("extend") ? static_cast<int>(a["extend"].get<double>()) : -1);
    if (split.opaque == 0)
        fail("invalid_argument", "The picture '" + imagePath + "' has no opaque pixel to cut.",
             "Use a picture of the character on a transparent background (image.remove_background makes one).");

    Json warnings = Json::array();
    for (const std::string& n : split.jointsOutside)
        warnings.push_back("The joint '" + n +
                           "' is on a transparent pixel: the cut around it may leave the wrong pixels in its part.");
    Json partList = Json::array();
    std::vector<Rig2DPart> parts;
    long extendedTotal = 0;
    for (std::size_t k = 0; k < split.parts.size(); ++k) {
        const SplitPart& sp = split.parts[k];
        if (sp.image.empty()) {
            warnings.push_back("The bone '" + sp.name +
                               "' got no pixel: its joint is not near any part of the figure, so it has no part.");
            continue;
        }
        if (sp.pieces > 1)
            warnings.push_back(
                "The part '" + sp.name + "' is " + std::to_string(sp.pieces) +
                " separate pieces: a joint is probably misplaced, or the figure has a loose bit near it.");
        extendedTotal += sp.extended;
        const std::string rel = stem + ".parts/" + sp.name + ".png";
        const stdfs::path path = project_write_file(projectDir, rel);
        const auto png = encode_png(sp.image);
        std::string err;
        if (!tooling_detail::write_file(path, std::string_view(reinterpret_cast<const char*>(png.data()), png.size()),
                                        &err))
            fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
        Rig2DPart part;
        part.name = sp.name;
        part.bone = sp.name;
        part.image = rel;
        part.x = sp.x;
        part.y = sp.y;
        part.width = sp.image.width;
        part.height = sp.image.height;
        part.pivot = std::make_pair(sp.jointX, sp.jointY);
        part.layer = templateIndex[k];
        parts.push_back(part);
        partList.push_back(Json::object({{"bone", sp.name},
                                         {"image", rel},
                                         {"x", sp.x},
                                         {"y", sp.y},
                                         {"width", sp.image.width},
                                         {"height", sp.image.height},
                                         {"pixels", sp.pixels},
                                         {"extendedPixels", sp.extended},
                                         {"extendDepth", sp.depth},
                                         {"pieces", sp.pieces}}));
    }

    Rig2DBuildOptions options;
    options.out = out;
    if (a.contains("name")) options.name = a["name"].get<std::string>();
    options.figureWidth = img.width;
    options.figureHeight = img.height;
    options.ik = tooling_detail::arg_bool(a, "ik", true);
    options.springs = tooling_detail::arg_bool(a, "springs", true);
    options.puppet = tooling_detail::arg_bool(a, "puppet", true);
    options.skin = tooling_detail::arg_bool(a, "skin", true);
    options.pixelArt = tooling_detail::arg_bool(a, "pixelArt", false);
    options.overwrite = overwrite;
    Result<Json> built = build_rig2d(projectDir, *tmpl, parts, options);
    if (!built.ok()) {
        // The parts are on disk already; say what the cut found, so the answer is not lost with the rig.
        std::string hint = built.error().hint;
        for (const Json& w : warnings) hint += (hint.empty() ? "" : " ") + w.get<std::string>();
        fail("failed",
             built.error().message + " (the part pictures were written to " + stem + ".parts/ before the rig)", hint);
    }

    Json result = *built;
    if (!result.is_object()) result = Json::object();
    Json jointsOutside = Json::array();
    for (const std::string& n : split.jointsOutside) jointsOutside.push_back(n);
    result["split"] = Json::object({{"template", tmpl->id},
                                    {"image", imagePath},
                                    {"opaquePixels", split.opaque},
                                    {"extend", split.extend},
                                    {"extendedPixels", extendedTotal},
                                    {"parts", std::move(partList)},
                                    {"jointsOutside", std::move(jointsOutside)}});
    Json all = result.contains("warnings") && result["warnings"].is_array() ? result["warnings"] : Json::array();
    for (const Json& w : warnings) all.push_back(w);
    result["warnings"] = std::move(all);
    return result;
}

}  // namespace fa::assets_detail
