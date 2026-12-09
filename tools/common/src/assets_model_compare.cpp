// model.compare_reference: how a model document's silhouette matches a reference picture (docs/modeling/MODELING_GAME.md, "Compare with a reference
// picture"). The measuring is fa/tooling/model_compare.h; this file reads the arguments, draws the difference picture and writes the
// result.
#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>

#include "assets_internal.h"
#include "assets_shots.h"
#include "fa/core/strings.h"
#include "fa/tooling/model_compare.h"
#include "fa/tooling/model_view.h"
#include "fa/tooling/project_fs.h"
#include "picture_canvas.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

using picture::Canvas;
using picture::Rgb;

constexpr const char* kCommand = "model.compare_reference";
constexpr int kModelRenderSide = 768;  // the model is drawn this big, then scaled to the frame
constexpr std::size_t kMaxRegions = 16;
constexpr std::size_t kMaxListedPictures = 20000;  // directory entries looked at to suggest a picture's name

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}

bool picture_extension(const std::string& rel) {
    const std::string ext = to_lower(fs::extension(rel));
    return ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".bmp" || ext == ".tga";
}

// The pictures of the project (project-relative, sorted) a misspelled name may have meant: hidden folders, node_modules and build
// folders are skipped, and at most kMaxListedPictures directory entries are looked at.
std::vector<std::string> list_project_pictures(const std::string& projectDir) {
    std::vector<std::string> found;
    std::error_code ec;
    const stdfs::path root(
        projectDir);  // projectDir is a native string (ANSI on Windows), like everywhere in the project API
    stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
    std::size_t looked = 0;
    for (; !ec && it != end && looked < kMaxListedPictures; it.increment(ec), ++looked) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        std::error_code typeEc;
        if (it->is_directory(typeEc)) {
            if ((!name.empty() && name[0] == '.') || name == "node_modules" || name == "build")
                it.disable_recursion_pending();
            continue;
        }
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        if (picture_extension(rel)) found.push_back(rel);
    }
    std::sort(found.begin(), found.end());
    return found;
}

struct ViewSpec {
    std::string name;
    double yaw = 0, pitch = 0;
    bool orthographic = true;
};

const std::vector<ViewSpec>& named_views() {
    static const std::vector<ViewSpec> views = {{"front", 0, 0, true},           {"back", 180, 0, true},
                                                {"left", 90, 0, true},           {"right", -90, 0, true},
                                                {"three_quarter", 35, 20, true}, {"top", 0, 89, true}};
    return views;
}

double number_at(const Json& v, const std::string& pointer, double lo, double hi, const char* hint) {
    if (!v.is_number()) arg_error(kCommand, pointer, "must be a number, got " + describe_json_value(v) + ".", hint);
    const double x = v.get<double>();
    if (!(x >= lo && x <= hi))
        arg_error(kCommand, pointer, std::format("must be from {} to {}, got {}.", lo, hi, x), hint);
    return x;
}

ViewSpec view_arg(const Json& a) {
    if (!a.contains("view") || a["view"].is_null()) return named_views().front();
    const Json& v = a["view"];
    if (v.is_string()) {
        std::vector<std::string> names;
        for (const ViewSpec& s : named_views()) {
            if (s.name == v.get<std::string>()) return s;
            names.push_back(s.name);
        }
        arg_error(kCommand, "/view", "'" + v.get<std::string>() + "' is not a view name.",
                  did_you_mean(v.get<std::string>(), names) + " Views: " + join(names, ", ") +
                      ", or {\"yaw\":..,\"pitch\":..}.");
    }
    if (!v.is_object())
        arg_error(kCommand, "/view", "must be a view name or an object, got " + describe_json_value(v) + ".",
                  "Examples: \"front\", \"three_quarter\", {\"yaw\":35,\"pitch\":15,\"orthographic\":false}.");
    check_arg_keys(kCommand, v, "/view", {"yaw", "pitch", "orthographic"});
    ViewSpec s;
    s.name = "custom";
    if (v.contains("yaw"))
        s.yaw =
            number_at(v["yaw"], "/view/yaw", -360, 360, "Degrees: 0 looks at the model's +Z side, 90 at its +X side.");
    if (v.contains("pitch"))
        s.pitch = number_at(v["pitch"], "/view/pitch", -89, 89, "Degrees above the horizon, -89 to 89 (top is 89).");
    if (v.contains("orthographic")) {
        if (!v["orthographic"].is_boolean())
            arg_error(kCommand, "/view/orthographic",
                      "must be true or false, got " + describe_json_value(v["orthographic"]) + ".",
                      "true (the default) draws with no perspective, like a drawing.");
        s.orthographic = v["orthographic"].get<bool>();
    }
    return s;
}

std::vector<ModelCompareBand> regions_arg(const Json& a) {
    if (!a.contains("regions") || a["regions"].is_null()) return default_model_compare_bands();
    const Json& list = a["regions"];
    const char* hint = "A list like [{\"name\":\"head\",\"from\":0,\"to\":0.2}]: bands of the silhouette's height, 0 "
                       "the top, 1 the bottom.";
    if (!list.is_array() || list.empty())
        arg_error(kCommand, "/regions",
                  "must be a non-empty list of {name, from, to}, got " + describe_json_value(list) + ".", hint);
    if (list.size() > kMaxRegions)
        arg_error(kCommand, "/regions", std::format("has {} bands; at most {} are measured.", list.size(), kMaxRegions),
                  hint);
    std::vector<ModelCompareBand> out;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const std::string at = "/regions/" + std::to_string(i);
        const Json& r = list[i];
        if (!r.is_object())
            arg_error(kCommand, at, "must be an object {name, from, to}, got " + describe_json_value(r) + ".", hint);
        check_arg_keys(kCommand, r, at, {"name", "from", "to"});
        for (const char* key : {"name", "from", "to"})
            if (!r.contains(key)) arg_error(kCommand, at + "/" + key, std::string("is missing."), hint);
        if (!r["name"].is_string() || r["name"].get<std::string>().empty())
            arg_error(kCommand, at + "/name", "must be a non-empty text.", hint);
        ModelCompareBand b;
        b.name = r["name"].get<std::string>();
        for (const ModelCompareBand& other : out)
            if (other.name == b.name)
                arg_error(kCommand, at + "/name", "'" + b.name + "' is used twice.", "Give each band its own name.");
        b.from = number_at(r["from"], at + "/from", 0, 1, hint);
        b.to = number_at(r["to"], at + "/to", 0, 1, hint);
        if (!(b.from < b.to))
            arg_error(kCommand, at, std::format("`from` ({}) must be less than `to` ({}).", b.from, b.to), hint);
        out.push_back(b);
    }
    return out;
}

constexpr Rgb kBoth{205, 208, 214}, kModelOnly{255, 145, 30}, kReferenceOnly{60, 150, 255}, kNeither{34, 37, 44};

std::string hex(Rgb c) { return std::format("#{:02x}{:02x}{:02x}", c.r, c.g, c.b); }

const char* kLegend = "orange: model only   blue: reference only   light grey: both";

Image difference_picture(const ModelCompareResult& r, const std::string& title, const std::string& detail) {
    constexpr int kHeader = 50, kFooter = 30, kPad = 10;
    const int frameW = std::max(r.frameWidth, 0), frameH = std::max(r.frameHeight, 0);
    const int width = std::max(frameW + 2 * kPad, 520);
    const int height = kHeader + std::max(frameH, 40) + kFooter;
    Canvas canvas(width, height, {22, 24, 28});
    const int ox = (width - frameW) / 2, oy = kHeader;
    for (int y = 0; y < frameH; ++y)
        for (int x = 0; x < frameW; ++x) {
            const std::uint8_t c = r.cells[std::size_t(y) * std::size_t(frameW) + std::size_t(x)];
            canvas.blend(ox + x, oy + y,
                         c == 1   ? kBoth
                         : c == 2 ? kModelOnly
                         : c == 3 ? kReferenceOnly
                                  : kNeither,
                         1.0);
        }
    canvas.text(title, kPad, 6, 16, {235, 238, 245});
    canvas.text(detail, kPad, 29, 13, {185, 192, 204});
    int x = kPad;
    const int ly = kHeader + std::max(frameH, 40) + 8;
    const struct {
        Rgb colour;
        const char* label;
    } legend[] = {{kModelOnly, "model only"}, {kReferenceOnly, "reference only"}, {kBoth, "both"}};
    for (const auto& item : legend) {
        canvas.rect(x, ly, x + 13, ly + 13, item.colour);
        canvas.text(item.label, x + 20, ly + 7, 13, {185, 192, 204}, 0, true);
        x += 20 + int(std::strlen(item.label)) * 8 + 24;
    }
    return std::move(canvas.img);
}

std::string percent(double v) { return std::format("{:.0f}%", v * 100.0); }

Json model_compare_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path", "document", "image", "view", "regions", "knobs", "out", "overwrite"});
    if (!a.contains("path") && !a.contains("document"))
        fail("invalid_argument",
             std::string(kCommand) + ": give `path` (a .model.json file) or `document` (the JSON itself).",
             "Example: {\"path\":\"assets/models/door.model.json\",\"image\":\"references/door.png\"}.");
    if (!a.contains("image") || !a["image"].is_string() || a["image"].get<std::string>().empty())
        fail("invalid_argument",
             std::string(kCommand) + ": `image` must be the project-relative path of the reference picture" +
                 (a.contains("image") ? ", got " + describe_json_value(a["image"]) + "." : " and is missing."),
             "Example: \"references/door.png\" (a PNG, JPG, BMP or TGA with a transparent or a flat-coloured "
             "background).");
    const ViewSpec view = view_arg(a);
    const std::vector<ModelCompareBand> bands = regions_arg(a);

    std::string outRel;
    stdfs::path outFile;
    if (a.contains("out") && !a["out"].is_null()) {
        if (!a["out"].is_string() || a["out"].get<std::string>().empty() ||
            to_lower(fs::extension(a["out"].get<std::string>())) != ".png")
            fail("invalid_argument", std::string(kCommand) + ": `out` must be a project-relative path ending in .png.",
                 "Example: \"docs/review/door-compare.png\". Leave it out to only look at the picture (nothing is "
                 "written to the "
                 "project).");
        outFile = caller_output_file(projectDir, a["out"].get<std::string>(), kCommand);
        outRel = output_spelling(a["out"].get<std::string>());
        std::error_code ec;
        if (!tooling_detail::arg_bool(a, "overwrite", false) && stdfs::exists(outFile, ec))
            fail("exists", "'" + outRel + "' already exists.",
                 "Pass overwrite: true to replace it, or choose another `out`.");
    }

    // The reference picture, before the model is built.
    auto norm = fs::normalize_checked(a["image"].get<std::string>());
    if (!norm.ok() || norm->empty())
        fail("invalid_argument",
             std::string(kCommand) + ": `image` '" + a["image"].get<std::string>() +
                 "' is not a project-relative path.",
             "The reference is a picture inside the project, e.g. \"references/door.png\". It is read and measured, "
             "never imported.");
    const std::string imageRel = *norm;
    if (!picture_extension(imageRel))
        fail("invalid_argument",
             std::string(kCommand) + ": `image` '" + imageRel + "' is not a PNG, JPG, BMP or TGA picture.",
             "Give the reference as a picture file; a video is not read here.");
    std::error_code ec;
    if (!stdfs::is_regular_file(project_file(projectDir, imageRel), ec)) {
        const std::vector<std::string> all = list_project_pictures(projectDir);
        fail("not_found", "'" + imageRel + "' does not exist.",
             all.empty()
                 ? "The project has no pictures; put the reference inside the project folder."
                 : (did_you_mean(imageRel, all).empty() ? std::string() : did_you_mean(imageRel, all) + " ") +
                       "Pictures: " +
                       join(std::vector<std::string>(
                                all.begin(), all.begin() + std::ptrdiff_t(std::min<std::size_t>(all.size(), 12))),
                            ", ") +
                       ".");
    }
    auto loaded = load_image(project_file(projectDir, imageRel), project_import_limits(projectDir));
    if (!loaded.ok())
        fail("invalid_argument", "'" + imageRel + "': " + loaded.error().message,
             loaded.error().hint.empty() ? "Save the reference as a PNG." : loaded.error().hint);

    LoadedModelMesh model = load_model_mesh(kCommand, projectDir, a);

    // The model seen from the reference's side.
    ModelViewItem item;
    item.mesh = &model.mesh;
    const std::vector<ModelViewItem> items = {item};
    const ModelViewFrame frame = frame_model_items(items);
    ModelViewOptions vo;
    vo.width = vo.height = kModelRenderSide;
    vo.yawDeg = view.yaw;
    vo.pitchDeg = view.pitch;
    vo.orthographic = view.orthographic;
    vo.center = frame.center;
    vo.radius = frame.radius;
    const SilhouetteMask modelMask = model_silhouette(items, vo);
    const ReferenceSilhouette referenceShape = reference_silhouette(*loaded);

    ModelCompareResult r = compare_silhouettes(modelMask, referenceShape.mask, bands);
    if (!referenceShape.measured) {
        r.complete = false;
        r.reason = referenceShape.reason;
    }

    Json result = obj({{"path", model.label}, {"image", imageRel}});
    if (!model.knobs.is_null()) result["knobs"] = model.knobs;  // the values this comparison used
    result["view"] = obj({{"name", view.name},
                          {"yaw", round_to(view.yaw, 2)},
                          {"pitch", round_to(view.pitch, 2)},
                          {"orthographic", view.orthographic}});
    result["complete"] = r.complete;
    Json refInfo = obj({{"width", loaded->width}, {"height", loaded->height}});
    if (!referenceShape.source.empty()) refInfo["shapeFrom"] = referenceShape.source;
    if (referenceShape.source == "background") {
        refInfo["background"] =
            Json::array({referenceShape.background[0], referenceShape.background[1], referenceShape.background[2]});
        refInfo["tolerance"] = kReferenceBackgroundTolerance;
    }
    if (referenceShape.measured) {
        refInfo["shapeCoverage"] = round_to(referenceShape.coverage, 4);
        refInfo["otherShapesIgnored"] = referenceShape.otherShapes;
        if (referenceShape.reducedBy > 1) refInfo["analysedReducedBy"] = referenceShape.reducedBy;
    }
    result["reference"] = refInfo;
    result["model"] =
        obj({{"triangles", model.mesh.triangle_count()}, {"mesh", model.shipped ? "gameReady" : "evaluated"}});

    Json steps = Json::array();
    if (r.complete) {
        result["silhouette"] = obj({{"measured", true},
                                    {"overlap", round_to(r.overlap, 4)},
                                    {"modelOnly", round_to(r.modelOnly, 4)},
                                    {"referenceOnly", round_to(r.referenceOnly, 4)}});
        result["contour"] = obj({{"measured", true},
                                 {"meanDistance", round_to(r.meanDistance, 4)},
                                 {"maxDistance", round_to(r.maxDistance, 4)}});
        Json regions = Json::array();
        const ModelCompareRegion* worst = nullptr;
        for (const ModelCompareRegion& region : r.regions) {
            Json j = obj({{"name", region.name},
                          {"from", round_to(region.from, 4)},
                          {"to", round_to(region.to, 4)},
                          {"measured", region.measured}});
            if (region.measured) {
                j["overlap"] = round_to(region.overlap, 4);
                j["angleMeasured"] = region.angleMeasured;
                if (region.angleMeasured)
                    j["contourAngleDeg"] = round_to(region.contourAngleDeg, 1);
                else
                    j["angleNote"] = "no outline direction could be told in this band (no outline pixel had a "
                                     "direction on both sides), so the angle is not reported.";
                if (!worst || region.overlap < worst->overlap) worst = &region;
            } else {
                j["reason"] = "neither silhouette has a pixel in this band.";
            }
            regions.push_back(j);
        }
        result["regions"] = regions;
        const double modelAspect = double(r.modelBox.width) / double(r.modelBox.height),
                     referenceAspect = double(r.referenceBox.width) / double(r.referenceBox.height);
        const double ratio = modelAspect / referenceAspect;
        if (ratio > 1.1 || ratio < 0.9)
            steps.push_back(std::format("At the same height the model is {} than the reference ({:.0f}% of its width): "
                                        "change the model's proportions, "
                                        "or check that the view is the one the reference shows.",
                                        ratio > 1 ? "wider" : "narrower", ratio * 100.0));
        if (worst && worst->overlap < 0.9)
            steps.push_back(
                worst->angleMeasured
                    ? std::format("The band that differs most is \"{}\" (overlap {}, outline direction off by {:.0f} "
                                  "degrees on average): look at that part of the picture and edit the nodes that make "
                                  "it.",
                                  worst->name, percent(worst->overlap), worst->contourAngleDeg)
                    : std::format("The band that differs most is \"{}\" (overlap {}): look at that part of the "
                                  "picture and edit the nodes that make it.",
                                  worst->name, percent(worst->overlap)));
        if (steps.empty())
            steps.push_back("The silhouettes agree within what the numbers can tell; compare the shading, colours and "
                            "details by eye.");
    } else {
        result["silhouette"] = obj({{"measured", false}, {"reason", r.reason}});
        result["contour"] = obj({{"measured", false}, {"reason", r.reason}});
        result["regions"] = Json::array();
        result["reason"] = r.reason;
        steps.push_back(r.reason);
    }
    result["alignment"] = obj(
        {{"commonHeight", r.commonHeight},
         {"modelScale", round_to(r.modelScale, 4)},
         {"referenceScale", round_to(r.referenceScale, 4)},
         {"modelBox",
          obj({{"x", r.modelBox.x}, {"y", r.modelBox.y}, {"width", r.modelBox.width}, {"height", r.modelBox.height}})},
         {"referenceBox", obj({{"x", r.referenceBox.x},
                               {"y", r.referenceBox.y},
                               {"width", r.referenceBox.width},
                               {"height", r.referenceBox.height}})},
         {"doc",
          "Both silhouettes are cut to their bounding box, scaled to commonHeight pixels tall (aspect kept) and "
          "centred; the scales are frame pixels per pixel of the model's rendering and of the reference picture."}});

    // The difference picture.
    const std::string title = model.label + "  vs  " + imageRel;
    const std::string detail =
        r.complete ? std::format("view {}   overlap {}   outline distance {:.1f}% of the height (worst {:.1f}%)",
                                 view.name, percent(r.overlap), r.meanDistance * 100.0, r.maxDistance * 100.0)
                   : "view " + view.name + "   not measured: " + r.reason;
    const Image pic = difference_picture(r, title, detail);
    result["legend"] = kLegend;
    result["colors"] =
        obj({{"modelOnly", hex(kModelOnly)}, {"referenceOnly", hex(kReferenceOnly)}, {"both", hex(kBoth)}});
    result["picture"] = obj({{"width", pic.width}, {"height", pic.height}, {"legend", kLegend}});
    if (!outRel.empty()) {
        const std::vector<std::uint8_t> png = encode_png(pic);
        std::string err;
        if (!tooling_detail::write_file(outFile,
                                        std::string_view(reinterpret_cast<const char*>(png.data()), png.size()), &err))
            fail("failed", err);
        result["written"] = outRel;
        result["$image"] = image_member(outFile, false);
    } else {
        result["$image"] = image_member(write_temporary_picture(projectDir, pic, "compare"), true);
        steps.push_back("Pass `out` to keep the picture as a PNG in the project.");
    }
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_model_compare_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.summary = "Measure how a model document's silhouette matches a reference picture seen from the same side: "
                   "overlap, outline "
                   "distance, and both per band of the height, with a picture of where they differ.";
    info.description =
        "Draws the model document from `view` (the side the REFERENCE `image` was drawn from; no camera is estimated), "
        "takes the "
        "reference's silhouette (its alpha, or else every pixel unlike the border's background colour; the largest "
        "shape), scales "
        "both to one height and measures. It never gives one score: `silhouette` (overlap, modelOnly, referenceOnly), "
        "`contour` "
        "(outline distance as a fraction of the height), `regions` (overlap and outline direction per band of the "
        "height) and a "
        "difference picture (orange model only, blue reference only, light grey both). `complete` is false, with a "
        "`reason`, when "
        "nothing could be measured: never a pass. Nothing in the project changes unless `out` keeps the picture. "
        "Example: {\"path\":\"assets/models/door.model.json\",\"image\":\"references/door.png\",\"view\":\"front\"} "
        "Details: docs/modeling/MODELING_GAME.md, \"Compare with a reference picture\"." FA_COMMAND_DETAILS
        "`view` is a name (\"front\" (the default), \"back\", \"left\", \"right\", \"three_quarter\", \"top\") or "
        "{yaw, pitch, "
        "orthographic?}: the model is drawn exactly from that side (orthographic by default; yaw 0 looks at the "
        "model's +Z side, 90 "
        "at its +X side, which is the model's left; \"right\" is yaw -90), so a reference seen from another angle or "
        "with strong "
        "perspective will not match however good the model is. The model is the mesh the game gets (the `gameReady` "
        "origin and merge "
        "applied). The reference's silhouette comes from its alpha channel when at least 1% of the picture (or of its "
        "border) is transparent (pixels at alpha 128 or more are shape); "
        "otherwise from the background colour, the per-channel median of the border pixels (every pixel within 32 "
        "levels of it is "
        "background; a border that is not a flat colour, and a shape that covers 99% of the picture, are "
        "reported, not guessed: leave a margin of background around the shape). Only the largest connected shape is "
        "kept "
        "(`reference.otherShapesIgnored` counts the rest). The bounding boxes are scaled to one height and centred "
        "(`alignment` "
        "lists the scales). `silhouette.overlap` is the intersection over the union of the two silhouettes; "
        "`modelOnly` and "
        "`referenceOnly` are the shares of the union only one covers (the three add up to 1). `contour.meanDistance` "
        "and "
        "`maxDistance` are the distance between the outlines (each outline pixel to the nearest pixel of the other, in "
        "both "
        "directions; the mean of the two means, and the largest) as a fraction of the silhouette height. `regions` are "
        "horizontal "
        "bands of the height (default head 0-0.2, upper 0.2-0.55, lower 0.55-0.85, feet 0.85-1, or your own `regions` "
        "[{name, from, to}], 0 the top), each with `overlap` (intersection over union inside the band) and "
        "`contourAngleDeg` (the "
        "mean angle between the two outlines' directions in the band: 0 = they run the same way, 90 = across; left "
        "out, "
        "with `angleMeasured: false`, when no direction could be told there). The "
        "picture comes "
        "back as $image in a temporary file; `out` (a project .png, `overwrite` to replace one) keeps it. The "
        "reference is read, "
        "never imported. `knobs` ({name: value}) compares the document with other values of its knobs; the result "
        "lists the "
        "knobs used.";
    const Json bandSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"name", "from", "to"})},
         {"properties",
          obj({{"name", Json::object({{"type", "string"}, {"description", "The band's name, shown in the result."}})},
               {"from", Json::object({{"type", "number"},
                                      {"minimum", 0},
                                      {"maximum", 1},
                                      {"description",
                                       "Where the band starts, as a fraction of the silhouette's height (0 = top)."}})},
               {"to", Json::object({{"type", "number"},
                                    {"minimum", 0},
                                    {"maximum", 1},
                                    {"description", "Where the band ends, as a fraction of the silhouette's height (1 "
                                                    "= bottom); more than `from`."}})}})}});
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"image"})},
         {"properties",
          obj({{"path",
                Json::object(
                    {{"type", "string"},
                     {"description", "The model document, project-relative, under assets/, ending in .model.json."}})},
               {"document", Json::object({{"type", "object"},
                                          {"description",
                                           "The document itself, as JSON, instead of a file (format is filled in)."}})},
               {"image",
                Json::object(
                    {{"type", "string"},
                     {"description", "The reference picture, project-relative (PNG, JPG, BMP or TGA): a transparent "
                                     "background (alpha) or a "
                                     "flat-coloured one, with one shape. It is read and measured, never imported."}})},
               {"view",
                Json::object(
                    {{"description",
                      "From where the reference was drawn: a name (front, back, left, right, three_quarter, top) or "
                      "{yaw, pitch, orthographic}: yaw in degrees (0 looks at the model's +Z side, 90 at its +X side), "
                      "pitch "
                      "degrees above the horizon (-89 to 89), orthographic true by default. Default \"front\". There "
                      "is no "
                      "camera estimation."},
                     {"oneOf",
                      Json::array(
                          {Json::object(
                               {{"type", "string"},
                                {"enum", Json::array({"front", "back", "left", "right", "three_quarter", "top"})}}),
                           Json::object(
                               {{"type", "object"},
                                {"additionalProperties", false},
                                {"properties",
                                 obj({{"yaw", Json::object({{"type", "number"},
                                                            {"minimum", -360},
                                                            {"maximum", 360},
                                                            {"description",
                                                             "Degrees around the model; 0 looks at its +Z side."}})},
                                      {"pitch", Json::object({{"type", "number"},
                                                              {"minimum", -89},
                                                              {"maximum", 89},
                                                              {"description", "Degrees above the horizon."}})},
                                      {"orthographic",
                                       Json::object(
                                           {{"type", "boolean"},
                                            {"description", "Draw with no perspective (default true)."}})}})}})})}})},
               {"regions",
                Json::object(
                    {{"type", "array"},
                     {"items", bandSchema},
                     {"description",
                      "Bands of the silhouette's height to measure, each {name, from, to} with from and to 0 (top) to "
                      "1 "
                      "(bottom). Default: head 0-0.2, upper 0.2-0.55, lower 0.55-0.85, feet 0.85-1. At most 16."}})},
               {"knobs", Json::object({{"type", "object"},
                                       {"description", "Values for the document's knobs, {name: value}, replacing "
                                                       "their defaults for this comparison. Nothing is written."}})},
               {"out",
                Json::object(
                    {{"type", "string"},
                     {"x-fa-path", "write"},
                     {"description",
                      "Keep the difference picture as a PNG at this project-relative path (ending in .png; needs the "
                      "writeProject capability, never inside .git or .factoria). Left out, it is a temporary file."}})},
               {"overwrite", Json::object({{"type", "boolean"},
                                           {"default", false},
                                           {"description", "Replace the file at `out` if it exists."}})}})}});
    mark_paths(info.inputSchema, "read", {"path", "image"});
    registry.add(info, [projectDir](const Json& args) {
        return model_compare_command(projectDir, args.is_null() ? Json::object() : args);
    });
    // Capabilities (capability.h): like model.preview, the picture is kept only at the `out` the caller names.
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, changes_state()}});
}

Json model_compare_reference_json(const std::string& projectDir, const Json& a) {
    return model_compare_command(projectDir, a);
}

}  // namespace fa::assets_detail
