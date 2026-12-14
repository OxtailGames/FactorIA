// The handlers of rig2d.create and rig2d.restore (docs/animation/ANIMATION_2D.md): read the parts (an explicit list, the layers of an
// image document or the PNGs of a folder), choose the template, build the prefab with build_rig2d and record it in assets.json
// with its recipe; rig2d.restore is the undo every call returns.
#include <algorithm>
#include <cmath>
#include <format>
#include <set>

#include "assets_internal.h"
#include "fa/core/det_math.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/serialize.h"
#include "image_edit.h"
#include "rig2d_build.h"
#include "rig2d_internal.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCreate = "rig2d.create";
constexpr const char* kRestore = "rig2d.restore";
constexpr std::size_t kMaxParts = 256;
constexpr long kMaxPixel = 100000;
constexpr double kPi = 3.14159265358979323846;

// A project path argument (nested ones too: the schema's x-fa-path marks reach only top-level properties): normalized and
// sandboxed, so `../x.png`, an absolute path and a link out of the project are refused before anything is read.
std::string project_rel(const std::string& projectDir, const char* command, const std::string& pointer,
                        const std::string& value, const std::string& example) {
    auto norm = fs::normalize_checked(value);
    if (!norm.ok() || norm->empty())
        arg_error(command, pointer, std::format("'{}' is not a path inside the project.", value),
                  "Use a project-relative path such as \"" + example + "\".");
    (void)project_file(projectDir, *norm);
    return *norm;
}

bool whole_number(const Json& v, long lo, long hi, long& out) {
    if (!v.is_number_integer()) return false;
    const long long n = v.get<long long>();
    if (n < lo || n > hi) return false;
    out = long(n);
    return true;
}

// ---- the parts ----------------------------------------------------------------------------------------------------------

std::vector<Rig2DPart> parts_from_list(const std::string& projectDir, const Json& list, bool& positioned) {
    if (!list.is_array() || list.empty())
        arg_error(kCreate, "/parts", "must be a non-empty array of {name, image, x, y}.",
                  "Example: [{\"name\":\"head\",\"image\":\"assets/hero/head.png\",\"x\":120,\"y\":10}].");
    if (list.size() > kMaxParts)
        arg_error(kCreate, "/parts",
                  std::format("{} parts is more than a rig has (at most {}).", list.size(), kMaxParts),
                  "A template has at most thirty bones: give one part per bone.");
    std::vector<Rig2DPart> out;
    int withXY = 0;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& j = list[i];
        const std::string ptr = std::format("/parts/{}", i);
        if (!j.is_object())
            arg_error(kCreate, ptr, "must be an object {name, image, x, y}, got " + describe_json_value(j),
                      "Example: {\"name\":\"head\",\"image\":\"assets/hero/head.png\",\"x\":120,\"y\":10}.");
        check_arg_keys(kCreate, j, ptr, {"name", "image", "bone", "x", "y", "pivot", "layer"});
        Rig2DPart p;
        if (!j.contains("name") || !j["name"].is_string() || j["name"].get<std::string>().empty())
            arg_error(kCreate, ptr + "/name", "is required: the part's name, whose words pick its bone.",
                      "Example: \"upper arm L\".");
        p.name = j["name"].get<std::string>();
        if (!j.contains("image") || !j["image"].is_string())
            arg_error(kCreate, ptr + "/image", "is required: the part's PNG, project-relative.",
                      "Example: \"assets/hero/arm.png\".");
        p.image =
            project_rel(projectDir, kCreate, ptr + "/image", j["image"].get<std::string>(), "assets/hero/arm.png");
        if (j.contains("bone")) {
            if (!j["bone"].is_string())
                arg_error(kCreate, ptr + "/bone", "must be a bone name.", "Example: \"arm_upper_l\".");
            p.bone = j["bone"].get<std::string>();
        }
        const bool hasX = j.contains("x"), hasY = j.contains("y");
        if (hasX != hasY)
            arg_error(kCreate, ptr + (hasX ? "/y" : "/x"), "x and y go together: give both or neither.",
                      "Where the picture's top-left corner sits in the figure, in pixels (y down).");
        long n = 0;
        if (hasX) {
            if (!whole_number(j["x"], -kMaxPixel, kMaxPixel, n))
                arg_error(kCreate, ptr + "/x", "must be a whole number of pixels from -100000 to 100000.",
                          "Example: 120.");
            p.x = int(n);
            if (!whole_number(j["y"], -kMaxPixel, kMaxPixel, n))
                arg_error(kCreate, ptr + "/y", "must be a whole number of pixels from -100000 to 100000.",
                          "Example: 40.");
            p.y = int(n);
            ++withXY;
        }
        if (j.contains("pivot")) {
            const Json& pv = j["pivot"];
            if (!pv.is_array() || pv.size() != 2 || !pv[0].is_number() || !pv[1].is_number() ||
                !std::isfinite(pv[0].get<double>()) || !std::isfinite(pv[1].get<double>()) ||
                std::abs(pv[0].get<double>()) > kMaxPixel || std::abs(pv[1].get<double>()) > kMaxPixel)
                arg_error(kCreate, ptr + "/pivot", "must be [x, y], the joint in figure pixels.",
                          "Example: [150, 96].");
            p.pivot = std::make_pair(pv[0].get<double>(), pv[1].get<double>());
        }
        if (j.contains("layer")) {
            if (!whole_number(j["layer"], -100000, 100000, n))
                arg_error(kCreate, ptr + "/layer", "must be a whole number from -100000 to 100000.",
                          "Higher draws in front.");
            p.layer = int(n);
        } else {
            p.layer = int(i);
        }
        out.push_back(std::move(p));
    }
    if (withXY != 0 && withXY != int(out.size()))
        arg_error(
            kCreate, "/parts", std::format("{} of {} parts have x and y and the others do not.", withXY, out.size()),
            "Give x and y to every part (a layered document has them), or to none: then the template lays them out.");
    positioned = withXY != 0;
    return out;
}

// The pixel layers of an image document (groups walked, hidden layers left out), bottom first.
void layers_of(const Json& layers, int offX, int offY, std::vector<Rig2DPart>& out, std::vector<std::string>& skipped) {
    if (!layers.is_array()) return;
    for (const Json& l : layers) {
        if (!l.is_object()) continue;
        const std::string name = l.value("name", std::string());
        if (l.contains("visible") && l["visible"].is_boolean() && !l["visible"].get<bool>()) continue;
        const int x = l.contains("x") && l["x"].is_number() ? int(std::clamp(l["x"].get<double>(), -1e5, 1e5)) : 0;
        const int y = l.contains("y") && l["y"].is_number() ? int(std::clamp(l["y"].get<double>(), -1e5, 1e5)) : 0;
        const std::string kind = l.value("kind", std::string());
        if (kind == "group") {
            layers_of(l.contains("layers") ? l["layers"] : Json(), offX + x, offY + y, out, skipped);
        } else if (l.contains("source") && l["source"].is_string()) {
            Rig2DPart p;
            p.name = name;
            p.image = l["source"].get<std::string>();
            p.x = offX + x;
            p.y = offY + y;
            p.layer = int(out.size());
            out.push_back(std::move(p));
        } else {
            skipped.push_back(name.empty() ? kind : name);
        }
    }
}

std::vector<Rig2DPart> parts_from_document(const std::string& projectDir, const std::string& rel,
                                           std::vector<std::string>& warnings) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text)
        arg_error(kCreate, "/image", std::format("'{}' cannot be read.", rel), "Import the PSD first (assets.import).");
    auto doc = parse_json(*text, rel);
    if (!doc.ok() || !doc->is_object() || !doc->contains("layers"))
        arg_error(kCreate, "/image",
                  std::format("'{}' is not a layered image document ({}).", rel,
                              doc.ok() ? "it has no `layers`" : doc.error().message),
                  "Give the .image.json an import of a PSD wrote, or a folder of PNGs.");
    std::vector<Rig2DPart> out;
    std::vector<std::string> skipped;
    layers_of((*doc)["layers"], 0, 0, out, skipped);
    if (!skipped.empty()) {
        std::string list;
        for (std::size_t i = 0; i < skipped.size() && i < 8; ++i) list += (i ? ", " : "") + skipped[i];
        warnings.push_back(
            std::format("{} layer(s) of '{}' are not pictures (only pixel layers with a `source` PNG are "
                        "parts) and were left out: {}.",
                        skipped.size(), rel, list));
    }
    if (out.empty())
        arg_error(kCreate, "/image", std::format("'{}' has no visible pixel layers.", rel),
                  "Each visible layer with a picture is one part.");
    if (out.size() > kMaxParts)
        arg_error(kCreate, "/image",
                  std::format("{} layers is more than a rig has (at most {}).", out.size(), kMaxParts),
                  "Hide or merge the layers that are not parts.");
    for (std::size_t i = 0; i < out.size(); ++i)
        out[i].image = project_rel(projectDir, kCreate, std::format("/image (layer '{}')", out[i].name), out[i].image,
                                   "assets/hero.layers/arm.png");
    return out;
}

std::vector<Rig2DPart> parts_from_folder(const std::string& projectDir, const std::string& rel) {
    std::vector<std::string> files;
    std::error_code ec;
    for (stdfs::directory_iterator it(project_file(projectDir, rel), ec), end; !ec && it != end; it.increment(ec)) {
        const auto u8 = it->path().filename().u8string();
        const std::string f(u8.begin(), u8.end());
        if (it->is_regular_file(ec) && ends_with(to_lower(f), ".png")) files.push_back(f);
    }
    std::sort(files.begin(), files.end());
    if (files.empty())
        arg_error(kCreate, "/image", std::format("the folder '{}' has no PNG files.", rel),
                  "One PNG per part, named after its bone: arm_upper_l.png, head.png.");
    if (files.size() > kMaxParts)
        arg_error(kCreate, "/image",
                  std::format("{} pictures is more than a rig has (at most {}).", files.size(), kMaxParts),
                  "Keep one picture per part.");
    std::vector<Rig2DPart> out;
    for (const std::string& f : files) {
        Rig2DPart p;
        p.name = f.substr(0, f.size() - 4);
        p.image = rel + "/" + f;
        p.layer = int(out.size());
        out.push_back(std::move(p));
    }
    return out;
}

// ---- the template -------------------------------------------------------------------------------------------------------

struct Fit {
    const Rig2DTemplate* tmpl = nullptr;
    int matched = 0, missing = 0;
};

Fit fit_of(const Rig2DTemplate& t, const std::vector<Rig2DPart>& parts) {
    std::set<int> bones;
    for (const Rig2DPart& p : parts) {
        int b = -1;
        if (!p.bone.empty())
            b = t.index(p.bone);
        else if (const Rig2DBoneDef* d = match_part_to_bone(t, p.name))
            b = t.index(d->name);
        if (b >= 0) bones.insert(b);
    }
    Fit f{&t, int(bones.size()), 0};
    for (std::size_t i = 0; i < t.bones.size(); ++i)
        if (!t.bones[i].optional && !bones.count(int(i))) ++f.missing;
    return f;
}

// The template that most parts are a bone of; on a tie the one that lacks fewer bones, then the first of the catalog.
const Rig2DTemplate& pick_template(const std::vector<Rig2DPart>& parts, std::string& tieWarning) {
    Fit best;
    std::vector<Fit> fits;
    for (const Rig2DTemplate& t : rig2d_templates()) {
        const Fit f = fit_of(t, parts);
        fits.push_back(f);
        if (!best.tmpl || f.matched > best.matched || (f.matched == best.matched && f.missing < best.missing)) best = f;
    }
    if (best.tmpl && best.matched > 0) {
        std::string tied;
        for (const Fit& f : fits)
            if (f.tmpl != best.tmpl && f.matched == best.matched && f.missing == best.missing)
                tied += (tied.empty() ? "" : ", ") + f.tmpl->id;
        if (!tied.empty())
            tieWarning = std::format("The parts fit '{}' as well as {}: the first of the catalog was chosen ('{}'; "
                                     "humanoid_front is never picked on a tie). Pass `template` to choose.",
                                     best.tmpl->id, tied, best.tmpl->id);
    }
    if (!best.tmpl || best.matched == 0) {
        std::string names;
        for (const Rig2DPart& p : parts) names += (names.empty() ? "" : ", ") + p.name;
        fail("invalid_argument", std::format("rig2d.create: no part name ({}) matches a bone of any template.", names),
             "Name the parts with the words rig2d.templates {\"template\":\"humanoid_side\"} lists (head, upper arm, "
             "thigh...), "
             "or give each part `bone`.");
    }
    return *best.tmpl;
}

// Parts with no position (a folder, or a list without x and y): each is centred on its bone's segment in the template's
// figure, whose height is what the pictures suggest (the median of picture size over the bone's length).
void lay_out(const std::string& projectDir, const Rig2DTemplate& tmpl, std::vector<Rig2DPart>& parts) {
    const ImportLimits limits = project_import_limits_or_default(projectDir);
    struct Item {
        const Rig2DBoneDef* def = nullptr;
        int w = 0, h = 0;
    };
    std::vector<Item> items(parts.size());
    std::vector<double> heights;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        auto img = imgedit::read_project_picture(projectDir, parts[i].image, limits);
        if (!img.ok()) arg_error(kCreate, std::format("/parts/{}/image", i), img.error().message, img.error().hint);
        items[i].w = img->width;
        items[i].h = img->height;
        items[i].def = !parts[i].bone.empty() ? tmpl.find(parts[i].bone) : match_part_to_bone(tmpl, parts[i].name);
        if (items[i].def && items[i].def->length > 0)
            heights.push_back(double(std::max(img->width, img->height)) / items[i].def->length);
    }
    std::sort(heights.begin(), heights.end());
    const double H = heights.empty() ? 1000.0 : std::max(16.0, heights[heights.size() / 2]), W = H * tmpl.aspect;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        const Rig2DBoneDef* d = items[i].def;
        double mx = 0, my = 0;
        if (d) {
            const double rad = d->angle * kPi / 180.0;
            mx = (d->x + 0.5 * d->length * det::f64::cos(rad) / tmpl.aspect) * W;
            my = (d->y - 0.5 * d->length * det::f64::sin(rad)) * H;
        }
        parts[i].x = int(std::lround(mx - items[i].w / 2.0));
        parts[i].y = int(std::lround(my - items[i].h / 2.0));
    }
}

// A folder has no layer order: far-side limbs go behind, then the tail and cape, the body, the near-side limbs, and the head in front;
// ties keep the template's order. (The right side is the far one in a side view.)
void order_layers(const Rig2DTemplate& tmpl, std::vector<Rig2DPart>& parts) {
    auto rank = [&](const Rig2DPart& p) {
        const Rig2DBoneDef* d = !p.bone.empty() ? tmpl.find(p.bone) : match_part_to_bone(tmpl, p.name);
        if (!d) return std::pair<int, int>{2, 1 << 20};
        int r = 2;
        if (d->role.rfind("tail", 0) == 0 || d->role.rfind("cape", 0) == 0)
            r = 0;
        else if (d->role.rfind("head", 0) == 0 || d->role.rfind("ear", 0) == 0 || d->role.rfind("hair", 0) == 0 ||
                 d->role.rfind("jaw", 0) == 0)
            r = 4;
        else if (d->side == Rig2DSide::Right)
            r = 1;
        else if (d->side == Rig2DSide::Left)
            r = 3;
        return std::pair<int, int>{r, tmpl.index(d->name)};
    };
    std::vector<std::size_t> order(parts.size());
    for (std::size_t i = 0; i < order.size(); ++i) order[i] = i;
    std::stable_sort(order.begin(), order.end(),
                     [&](std::size_t a, std::size_t b) { return rank(parts[a]) < rank(parts[b]); });
    for (std::size_t k = 0; k < order.size(); ++k) parts[order[k]].layer = int(k);
}

Json provenance_of(const std::string& projectDir, const Json& args, const std::string& prefabRel,
                   const Rig2DTemplate& tmpl, const std::vector<Rig2DPart>& parts, const std::string& source) {
    std::vector<std::string> inputs;
    if (!source.empty() && ends_with(to_lower(source), ".json")) inputs.push_back(source);
    for (const Rig2DPart& p : parts)
        if (std::find(inputs.begin(), inputs.end(), p.image) == inputs.end()) inputs.push_back(p.image);
    return Json::object(
        {{"origin", "original"},
         {"ai", false},
         {"kind", "prefab"},
         {"provider", std::string("factoria ") + kCreate},
         {"license", "CC0-1.0"},
         {"author", "factoria"},
         {"notes", std::format("A 2D rig of the '{}' template from {} part(s).", tmpl.id, parts.size())},
         {"date", assets::today()},
         {"recipe",
          make_recipe(projectDir, kCreate, recipe_args(args, {{"out", prefabRel}, {"template", tmpl.id}}), inputs)}});
}

Json undo_of(const std::string& rel, const Json& before, const Json& provenance) {
    return Json::object({{"command", kRestore},
                         {"args", Json::object({{"path", rel}, {"prefab", before}, {"provenance", provenance}})}});
}

Json prefab_before(const stdfs::path& file) {
    auto text = tooling_detail::read_file(file);
    if (!text) return nullptr;
    auto json = parse_json(*text, "prefab");
    return json.ok() ? *json : Json(nullptr);
}

}  // namespace

Json rig2d_create_command(const std::string& projectDir, const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", "rig2d.create expects an object.",
             "Example: "
             "{\"template\":\"humanoid_side\",\"image\":\"assets/hero.image.json\",\"out\":\"prefabs/"
             "hero.prefab.json\"}.");
    check_arg_keys(kCreate, a, "",
                   {"out", "template", "image", "parts", "name", "pixelsPerUnit", "ik", "springs", "puppet", "skin",
                    "pixelArt", "overwrite"});
    if (!a.contains("out") || !a["out"].is_string())
        arg_error(kCreate, "/out", "`out` is required: the prefab to write.", "Example: \"prefabs/hero.prefab.json\".");
    // what it writes is judged first, as every writer does (outside the project, .git and .factoria are refused with their own codes)
    const stdfs::path prefabAbs = project_write_file(projectDir, a["out"].get<std::string>());
    const std::string prefabRel =
        project_rel(projectDir, kCreate, "/out", a["out"].get<std::string>(), "prefabs/hero.prefab.json");
    if (!ends_with(to_lower(prefabRel), ".prefab.json"))
        arg_error(kCreate, "/out", std::format("'{}' does not end in .prefab.json.", prefabRel),
                  "Use a path such as \"prefabs/hero.prefab.json\".");
    if (a.contains("parts") == a.contains("image"))
        arg_error(
            kCreate, a.contains("parts") ? "/parts" : "", "give `parts` or `image`, one of them.",
            "`image` is a layered image document (an imported PSD) or a folder of PNGs; `parts` lists the pictures.");
    for (const char* key : {"template", "name"})
        if (a.contains(key) && !a[key].is_string())
            arg_error(kCreate, std::string("/") + key, "must be a string, got " + describe_json_value(a[key]), "");
    for (const char* key : {"ik", "springs", "puppet", "skin", "pixelArt", "overwrite"})
        if (a.contains(key) && !a[key].is_boolean())
            arg_error(kCreate, std::string("/") + key, "must be true or false, got " + describe_json_value(a[key]), "");
    Rig2DBuildOptions options;
    options.out = prefabRel;
    options.name = a.value("name", std::string());
    if (a.contains("pixelsPerUnit")) {
        if (!a["pixelsPerUnit"].is_number() || !(a["pixelsPerUnit"].get<double>() >= 1) ||
            !(a["pixelsPerUnit"].get<double>() <= 10000))
            arg_error(kCreate, "/pixelsPerUnit", "must be a number from 1 to 10000.",
                      "World units are pixels divided by this: 100.");
        options.pixelsPerUnit = a["pixelsPerUnit"].get<double>();
    }
    options.ik = a.value("ik", true);
    options.springs = a.value("springs", true);
    options.puppet = a.value("puppet", true);
    options.skin = a.value("skin", true);
    options.pixelArt = a.value("pixelArt", false);
    options.overwrite = a.value("overwrite", false);

    const Rig2DTemplate* chosen = nullptr;
    if (a.contains("template") && !a["template"].get<std::string>().empty()) {
        const std::string id = a["template"].get<std::string>();
        chosen = find_rig2d_template(id);
        if (!chosen)
            fail("not_found", std::format("rig2d.create /template: there is no 2D rig template '{}'.", id),
                 did_you_mean(id, rig2d_template_ids()));
    }

    // ---- the parts
    std::vector<std::string> warnings;
    std::vector<Rig2DPart> parts;
    std::string source;
    bool positioned = true, fromFolder = false;
    if (a.contains("parts")) {
        parts = parts_from_list(projectDir, a["parts"], positioned);
    } else {
        if (!a["image"].is_string())
            arg_error(kCreate, "/image", "must be a path, got " + describe_json_value(a["image"]), "");
        source = project_rel(projectDir, kCreate, "/image", a["image"].get<std::string>(), "assets/hero.image.json");
        std::error_code ec;
        if (stdfs::is_directory(project_file(projectDir, source), ec)) {
            parts = parts_from_folder(projectDir, source);
            positioned = false;
            fromFolder = true;
        } else {
            parts = parts_from_document(projectDir, source, warnings);
        }
    }
    std::string tieWarning;
    const Rig2DTemplate& tmpl = chosen ? *chosen : pick_template(parts, tieWarning);
    const bool detected = chosen == nullptr;
    if (!tieWarning.empty()) warnings.push_back(tieWarning);
    if (!a.contains("parts")) {
        // the pictures of a document or a folder are read here, so a bad one is reported at /image with its file name
        const ImportLimits limits = project_import_limits_or_default(projectDir);
        for (const Rig2DPart& part : parts) {
            auto img = imgedit::read_project_picture(projectDir, part.image, limits);
            if (!img.ok())
                arg_error(kCreate, "/image", std::format("'{}': {}", part.image, img.error().message),
                          img.error().hint);
        }
    }
    if (fromFolder) order_layers(tmpl, parts);
    if (!positioned) {
        lay_out(projectDir, tmpl, parts);
        warnings.push_back(
            "The pictures had no positions: they were laid out where the template puts each bone, so the joints "
            "are the template's. Give `parts` with x and y (or a layered document) for exact joints.");
    }

    require_usable_manifest(
        projectDir);  // before the prefab changes: a broken assets.json must not leave a written file and an error
    std::error_code existsEc;
    const bool exists = stdfs::exists(prefabAbs, existsEc);
    if (exists && !options.overwrite)
        fail("exists", std::format("'{}' already exists.", prefabRel),
             "Pass overwrite: true to replace it (the whole prefab: entities added to it by hand are not kept), or "
             "choose "
             "another `out`.");
    const Json before = prefab_before(prefabAbs);
    if (exists && before.is_null())
        fail("invalid_argument",
             std::format("'{}' exists but is not a readable prefab, so rig2d.create could not give it back on undo.",
                         prefabRel),
             "Move or delete the file, or choose another `out`.");
    auto built = build_rig2d(projectDir, tmpl, parts, options);
    if (!built.ok()) fail("invalid_argument", built.error().message, built.error().hint);
    Json result = std::move(*built);
    const Json prov = provenance_of(projectDir, a, prefabRel, tmpl, parts, source);
    Json previous = nullptr;
    {
        ProjectRootGuard root(projectDir);
        auto r = assets::update_entry(prefabRel, [&](Json& e) {
            if (e.contains("provenance") && e["provenance"].is_object()) previous = e["provenance"];
            e["provenance"] = prov;
        });
        if (!r.ok())
            fail("failed", "The rig was written, but assets.json was not updated: " + r.error().message,
                 r.error().hint);
    }
    result["templateDetected"] = detected;
    result["written"] = Json::array({prefabRel});
    result["undo"] = undo_of(prefabRel, before, previous);
    if (!warnings.empty()) {
        Json all = result.contains("warnings") ? result["warnings"] : Json::array();
        for (const std::string& w : warnings) all.push_back(w);
        result["warnings"] = std::move(all);
    }
    return result;
}

Json rig2d_restore_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kRestore, a, "", {"path", "prefab", "provenance"});
    if (!a.contains("path") || !a["path"].is_string())
        arg_error(kRestore, "/path", "`path` is required: the prefab to put back.",
                  "Use the `undo` rig2d.create returned.");
    const stdfs::path abs = project_write_file(projectDir, a["path"].get<std::string>());
    const std::string rel =
        project_rel(projectDir, kRestore, "/path", a["path"].get<std::string>(), "prefabs/hero.prefab.json");
    if (!ends_with(to_lower(rel), ".prefab.json"))
        arg_error(kRestore, "/path", std::format("'{}' does not end in .prefab.json.", rel),
                  "Use the `undo` rig2d.create returned.");
    if (!a.contains("prefab"))
        fail("invalid_argument",
             "rig2d.restore: give `prefab`, the whole document to write, or null to delete the file.",
             "rig2d.create returns the call that undoes it as `undo`.");
    const Json& doc = a["prefab"];
    if (!doc.is_null() && !(doc.is_object() && doc.value("format", std::string()) == "factoria.prefab/1" &&
                            doc.contains("entity") && doc["entity"].is_object()))
        arg_error(kRestore, "/prefab",
                  "must be a prefab document ({\"format\":\"factoria.prefab/1\", entity}) or null.",
                  "Pass the `prefab` the undo returned.");
    const Json& pv = a.contains("provenance") ? a["provenance"] : Json();
    if (!pv.is_null() && !pv.is_object())
        arg_error(kRestore, "/provenance", "must be an object or null.", "Pass the `provenance` the undo returned.");
    require_usable_manifest(projectDir);
    const Json current = prefab_before(abs);
    std::error_code ecx;
    if (current.is_null() && stdfs::exists(abs, ecx))
        fail("invalid_argument",
             std::format("'{}' exists but is not a readable prefab, so rig2d.restore could not give it back on undo.",
                         rel),
             "Move or delete the file first.");
    bool deleted = false;
    if (doc.is_null()) {
        std::error_code ec;
        stdfs::remove(abs, ec);
        if (ec)
            fail("failed", std::format("Cannot delete '{}': {}", rel, ec.message()),
                 "Check that the file is not open elsewhere.");
        deleted = true;
    } else {
        std::string err;
        if (!tooling_detail::write_file(abs, dump_scene_json(doc), &err))
            fail("failed", std::format("Cannot write '{}': {}", rel, err), "Check that the folder is writable.");
    }
    Json previous = nullptr;
    {
        ProjectRootGuard root(projectDir);
        auto r = assets::update_entry(rel, [&](Json& e) {
            if (e.contains("provenance") && e["provenance"].is_object()) previous = e["provenance"];
            if (pv.is_object())
                e["provenance"] = pv;
            else
                e.erase("provenance");
        });
        if (!r.ok())
            fail("failed", "The prefab was restored, but assets.json was not updated: " + r.error().message,
                 r.error().hint);
    }
    return Json::object(
        {{"path", rel}, {"restored", !deleted}, {"deleted", deleted}, {"undo", undo_of(rel, current, previous)}});
}

}  // namespace fa::assets_detail
