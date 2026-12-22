// assets.compare_models (M88.2b): a model before and after an optimisation (a LOD, a simplified or quantised copy) as one sheet, the
// same camera for both, with the numbers that tell them apart. Also the helpers the view modes of model.preview share.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <optional>
#include <set>

#include "assets_model_views.h"
#include "assets_shots.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

using picture::Canvas;
using picture::Rgb;

constexpr const char* kCommand = "assets.compare_models";
constexpr std::size_t kMaxTextures = 64;
constexpr std::uint64_t kMaxTextureFileBytes = 256ull << 20;
constexpr std::size_t kHeaderBytes = 256 * 1024;  // what model_texture_sizes reads of a picture
constexpr std::size_t kMaxCells = 12;             // views x modes
constexpr std::size_t kMaxTriangles = 2000000;    // per side

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}
Json vec3_json(Vec3 v) { return Json::array({round_to(v.x, 4), round_to(v.y, 4), round_to(v.z, 4)}); }

struct ViewDef {
    const char* name;
    double yaw, pitch;
};
const ViewDef kViews[] = {{"three_quarter", 30, 20}, {"front", 0, 0},  {"right", 90, 0},
                          {"back", 180, 0},          {"left", 270, 0}, {"top", 0, 80}};
const ModelViewMode kModes[] = {ModelViewMode::Shaded, ModelViewMode::Normals, ModelViewMode::UvDensity,
                                ModelViewMode::Overdraw};

std::vector<std::string> view_names() {
    std::vector<std::string> v;
    for (const ViewDef& d : kViews) v.push_back(d.name);
    return v;
}
std::vector<std::string> mode_names() {
    std::vector<std::string> v;
    for (ModelViewMode m : kModes) v.push_back(model_view_mode_name(m));
    return v;
}

// A list of names from `allowed` (no repeats), or `def` when the key is absent.
std::vector<std::string> name_list(const Json& a, const char* key, const std::vector<std::string>& allowed,
                                   const std::vector<std::string>& def, const char* what) {
    if (!a.contains(key) || a[key].is_null()) return def;
    const std::string ptr = std::string("/") + key;
    if (!a[key].is_array() || a[key].empty())
        arg_error(kCommand, ptr,
                  "must be a non-empty list of " + std::string(what) + ", got " + describe_json_value(a[key]) + ".",
                  "Allowed: " + join(allowed, ", ") + ".");
    std::vector<std::string> out;
    for (std::size_t i = 0; i < a[key].size(); ++i) {
        const Json& v = a[key][i];
        if (!v.is_string() || std::find(allowed.begin(), allowed.end(), v.get<std::string>()) == allowed.end())
            arg_error(kCommand, ptr + "/" + std::to_string(i),
                      "is " + describe_json_value(v) + ", not one of the " + what + ".",
                      v.is_string()
                          ? did_you_mean(v.get<std::string>(), allowed) + " Allowed: " + join(allowed, ", ") + "."
                          : "Allowed: " + join(allowed, ", ") + ".");
        if (std::find(out.begin(), out.end(), v.get<std::string>()) == out.end()) out.push_back(v.get<std::string>());
    }
    return out;
}

using Kind = ModelSideKind;
using Side = ModelCompareSide;

const char* kind_name(Kind k) { return k == Kind::Document ? "document" : k == Kind::Glb ? "glb" : "gltf"; }

// The model files of the project, for the "did you mean" of a path that does not exist.
std::vector<std::string> model_files(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = project_file(projectDir, "assets");
    std::size_t seen = 0;
    for (stdfs::recursive_directory_iterator it(root, ec), end; !ec && it != end; it.increment(ec)) {
        if (++seen > 5000 || out.size() >= 200) break;
        if (!it->is_regular_file(ec)) continue;
        std::string rel = "assets/" + fs::path_to_utf8(it->path().lexically_relative(root));
        std::replace(rel.begin(), rel.end(), '\\', '/');
        const std::string low = to_lower(rel);
        if (ends_with(low, ".glb") || ends_with(low, ".gltf") || ends_with(low, kModelDocSuffix)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// The file named by argument `key`: its path, kind and size, checked before anything is read.
Side find_side(const std::string& projectDir, const Json& a, const char* key) {
    const std::string ptr = std::string("/") + key;
    if (!a.contains(key) || a[key].is_null())
        arg_error(kCommand, ptr, "is missing.",
                  "Give the model files to compare, e.g. "
                  "{\"before\":\"assets/models/tree.glb\",\"after\":\"assets/models/tree.lod1.glb\"}.");
    if (!a[key].is_string())
        arg_error(kCommand, ptr, "must be a project-relative path, got " + describe_json_value(a[key]) + ".",
                  "A .glb, .gltf or .model.json file, e.g. \"assets/models/tree.glb\".");
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok() || norm->empty())
        arg_error(kCommand, ptr, "'" + a[key].get<std::string>() + "' is not a project-relative path.",
                  "Use a path inside the project like \"assets/models/tree.glb\".");
    const std::string low = to_lower(*norm);
    Side s;
    s.path = *norm;
    if (ends_with(low, kModelDocSuffix))
        s.kind = Kind::Document;
    else if (ends_with(low, ".glb"))
        s.kind = Kind::Glb;
    else if (ends_with(low, ".gltf"))
        s.kind = Kind::Gltf;
    else
        arg_error(kCommand, ptr, "'" + *norm + "' is not a model file.",
                  "Compare .glb, .gltf or .model.json files (textures and scenes are not models).");
    const stdfs::path file = project_file(projectDir, *norm);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) {
        const std::vector<std::string> all = model_files(projectDir);
        fail("not_found", std::string(kCommand) + " " + ptr + ": '" + *norm + "' does not exist.",
             all.empty()
                 ? "Export or import a model first (assets.import, model.bake)."
                 : did_you_mean(*norm, all) + " Models: " +
                       join(std::vector<std::string>(all.begin(), all.begin() + std::min<std::size_t>(all.size(), 12)),
                            ", ") +
                       ".");
    }
    s.fileBytes = stdfs::file_size(file, ec);
    if (ec) s.fileBytes = 0;
    return s;
}

// Reads the mesh of `s` (found by find_side) and what the views need of it.
void load_side(const std::string& projectDir, const char* key, Side& s) {
    const std::string ptr = std::string("/") + key;
    const std::string* norm = &s.path;
    if (s.kind == Kind::Document) {
        LoadedModelMesh loaded = load_model_mesh(kCommand, projectDir, Json::object({{"path", s.path}}));
        s.mesh = std::move(loaded.mesh);
    } else {
        // read_gltf_mesh names a texture by its path under the VFS project root: the root is this project while it reads (unless
        // the caller holds it, see tl_project_root_held).
        std::optional<ProjectRootGuard> root;
        if (!tl_project_root_held) root.emplace(projectDir);
        // The project-relative path (like the other readers): a texture is then named by its project path, which the density view
        // looks up; an absolute path would name it by the machine's path.
        auto read = read_gltf_mesh(s.path, project_import_limits(projectDir));
        if (!read.ok())
            fail("failed", std::string(kCommand) + " " + ptr + ": " + *norm + ": " + read.error().message,
                 read.error().hint.empty()
                     ? "Open it with assets.inspect, or re-import it, to see what is wrong with the file."
                     : read.error().hint);
        s.mesh = std::move(read->data);
        // A picture inside the file has no project path: name it "embedded:<material>" so the density view can size it.
        for (const GltfEmbeddedImage& e : read->embedded) {
            if (!e.is(MeshMap::BaseColor)) continue;  // the density is measured on the base colour picture
            auto dims = image_size(e.bytes.data(), e.bytes.size());
            if (!dims.ok() || dims->width <= 0 || dims->height <= 0) continue;
            const std::string name = "embedded:" + std::to_string(e.material);
            s.textureSizes[name] = {dims->width, dims->height};
            for (std::size_t i = 0; i < s.mesh.submeshes.size() && i < read->submeshMaterial.size(); ++i)
                if (read->submeshMaterial[i] == e.material && s.mesh.submeshes[i].material.texture.empty())
                    s.mesh.submeshes[i].material.texture = name;
        }
    }
    std::set<std::string> names;
    for (const MeshSubmesh& sm : s.mesh.submeshes) names.insert(sm.material.name);
    s.materials = names.size();
    if (s.mesh.positions.size() >= 3) {
        s.lo = s.hi = {s.mesh.positions[0], s.mesh.positions[1], s.mesh.positions[2]};
        for (std::size_t i = 0; i + 2 < s.mesh.positions.size(); i += 3) {
            const Vec3 p{s.mesh.positions[i], s.mesh.positions[i + 1], s.mesh.positions[i + 2]};
            s.lo = min(s.lo, p);
            s.hi = max(s.hi, p);
        }
    }
    for (const auto& [name, size] : model_texture_sizes(projectDir, s.mesh)) s.textureSizes[name] = size;
}

Json side_json(const Side& s) {
    return Json::object(
        {{"path", s.path},
         {"kind", kind_name(s.kind)},
         {"triangles", s.mesh.triangle_count()},
         {"vertices", s.mesh.vertex_count()},
         {"materials", s.materials},
         {"fileBytes", s.fileBytes},
         {"bounds",
          Json::object({{"min", vec3_json(s.lo)}, {"max", vec3_json(s.hi)}, {"size", vec3_json(s.hi - s.lo)}})}});
}

std::string with_commas(std::uint64_t n) {
    const std::string digits = std::to_string(n);
    std::string out;
    for (std::size_t i = 0; i < digits.size(); ++i) {
        if (i > 0 && (digits.size() - i) % 3 == 0) out += ',';
        out += digits[i];
    }
    return out;
}

std::string side_line(const Side& s) {
    return std::format("{} triangles  {} vertices  {} material{}  {} bytes", with_commas(s.mesh.triangle_count()),
                       with_commas(s.mesh.vertex_count()), s.materials, s.materials == 1 ? "" : "s",
                       with_commas(s.fileBytes));
}

// Both sides of `a` ({before, after}), found, loaded and checked against the triangle cap; CommandError with the pointer of the argument.
// `forCommand` false (the editor's Model compare window): the too_large message names the file and the cap only, without the
// command's argument pointer and the advice about its views and modes.
ModelCompareSides load_sides_checked(const std::string& projectDir, const Json& a, bool forCommand = true) {
    ModelCompareSides sides;
    sides.before = find_side(projectDir, a, "before");
    sides.after = find_side(projectDir, a, "after");
    load_side(projectDir, "before", sides.before);
    load_side(projectDir, "after", sides.after);
    for (const Side* s : {&sides.before, &sides.after})
        if (s->mesh.triangle_count() > kMaxTriangles) {
            if (!forCommand)
                fail("too_large",
                     std::format("'{}' has {} triangles; the most a side of the comparison may have is {}.", s->path,
                                 with_commas(s->mesh.triangle_count()), with_commas(kMaxTriangles)),
                     "Compare a lighter version of the model (a LOD, or the model simplified) instead: every triangle "
                     "of both sides is drawn on the CPU.");
            fail("too_large",
                 std::format("{} /{}: '{}' has {} triangles; the most a side may have is {}.", kCommand,
                             s == &sides.before ? "before" : "after", s->path, s->mesh.triangle_count(), kMaxTriangles),
                 "The software renderer draws every triangle of every picture. Compare a LOD instead "
                 "(model.generate_lods makes them), or ask for fewer views x modes.");
        }
    return sides;
}

// {"before", "after", "differences"}: the numbers of the result, and of the editor's Model compare window.
Json numbers_json(const Side& before, const Side& after) {
    const double saved = double(before.fileBytes) - double(after.fileBytes);
    const bool haveTriangles = !before.mesh.indices.empty();
    const double triRatio =
        haveTriangles ? double(after.mesh.triangle_count()) / double(before.mesh.triangle_count()) : 0;
    Json differences = Json::object(
        {{"boundsDelta", Json::object({{"min", vec3_json(after.lo - before.lo)},
                                       {"max", vec3_json(after.hi - before.hi)},
                                       {"size", vec3_json((after.hi - after.lo) - (before.hi - before.lo))}})}});
    // A model document's size is the size of its recipe, not of a mesh file: against a .glb it says nothing, so no saving
    // is given (null) when either side is a document; the sizes are still in each side.
    const bool comparableBytes = before.kind != Kind::Document && after.kind != Kind::Document;
    differences["bytesSaved"] = comparableBytes ? Json(std::int64_t(saved)) : Json();
    differences["bytesSavedPercent"] =
        comparableBytes && before.fileBytes > 0 ? Json(round_to(saved * 100.0 / double(before.fileBytes), 2)) : Json();
    differences["triangleRatio"] = haveTriangles ? Json(round_to(triRatio, 4)) : Json();
    differences["vertexRatio"] =
        before.mesh.vertex_count() > 0
            ? Json(round_to(double(after.mesh.vertex_count()) / double(before.mesh.vertex_count()), 4))
            : Json();
    differences["trianglesRemoved"] =
        std::int64_t(before.mesh.triangle_count()) - std::int64_t(after.mesh.triangle_count());
    return Json::object({{"before", side_json(before)}, {"after", side_json(after)}, {"differences", differences}});
}

Json compare_models(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"before", "after", "views", "modes", "size"});
    const std::vector<std::string> views = name_list(a, "views", view_names(), {"three_quarter"}, "views");
    const std::vector<std::string> modes = name_list(a, "modes", mode_names(), {"shaded"}, "view modes");
    if (views.size() * modes.size() > kMaxCells)
        arg_error(kCommand, "/views",
                  std::format("{} views x {} modes is {} pictures; the most is {}.", views.size(), modes.size(),
                              views.size() * modes.size(), kMaxCells),
                  "Ask for fewer views or modes, or call it again for the rest.");
    int cell = 256;
    if (a.contains("size") && !a["size"].is_null()) {
        if (!a["size"].is_number() || a["size"].get<double>() != std::floor(a["size"].get<double>()) ||
            a["size"].get<double>() < 96 || a["size"].get<double>() > 512)
            arg_error(kCommand, "/size",
                      "must be a whole number of pixels from 96 to 512, got " + describe_json_value(a["size"]) + ".",
                      "The side of each picture; the default is 256.");
        cell = int(a["size"].get<double>());
    }
    ModelCompareSides sides = load_sides_checked(projectDir, a);
    Side& before = sides.before;
    Side& after = sides.after;

    // One camera for both sides: framed on the union of their bounds, so a size difference reads as one.
    ModelViewItem bi, ai;
    bi.mesh = &before.mesh;
    ai.mesh = &after.mesh;
    const ModelViewFrame frame = frame_model_items({bi, ai});

    // Each picture has a strip under it with its label; a mode with a colour key (uvDensity, overdraw) gets a second line for
    // the key, so it never covers the label. A narrow cell has no key (the legends list carries the words).
    constexpr int kPad = 8, kHeader = 76, kStrip = 22, kKeyLine = 18;
    const auto key_height = [&](ModelViewMode m) {
        return cell >= 192 && !model_view_legend_swatches(m).empty() ? kKeyLine : 0;
    };
    const auto mode_of = [](const std::string& name) {
        for (ModelViewMode m : kModes)
            if (name == model_view_mode_name(m)) return m;
        return ModelViewMode::Shaded;
    };
    const int rows = int(views.size() * modes.size());
    int height = kHeader + kPad;
    for (const std::string& modeName : modes)
        height += int(views.size()) * (cell + kStrip + key_height(mode_of(modeName)) + kPad);
    const int width = 2 * cell + 3 * kPad;
    Canvas canvas(width, height, {22, 24, 28});
    canvas.text("before", kPad + 2, 6, 17, {235, 238, 245});
    canvas.text("after", 2 * kPad + cell + 2, 6, 17, {235, 238, 245});
    canvas.text(before.path, kPad + 2, 28, 12, {185, 192, 204});
    canvas.text(after.path, 2 * kPad + cell + 2, 28, 12, {185, 192, 204});
    canvas.text(side_line(before), kPad + 2, 44, 11, {150, 160, 175});
    canvas.text(side_line(after), 2 * kPad + cell + 2, 44, 11, {150, 160, 175});

    const double saved = double(before.fileBytes) - double(after.fileBytes);
    const bool haveTriangles = !before.mesh.indices.empty();
    const double triRatio =
        haveTriangles ? double(after.mesh.triangle_count()) / double(before.mesh.triangle_count()) : 0;
    const bool comparableBytes = before.kind != Kind::Document && after.kind != Kind::Document;
    std::string diff = comparableBytes ? std::format("file {}{} bytes", saved >= 0 ? "saves " : "grows by ",
                                                     with_commas(std::uint64_t(std::fabs(saved))))
                                       : std::string("file sizes: not comparable (a model document is a recipe)");
    if (haveTriangles) diff += std::format("   triangles x{:.3f}", triRatio);
    canvas.text(diff, kPad + 2, 60, 12, {120, 200, 150});

    Json viewList = Json::array(), legends = Json::array();
    ModelViewOptions vo;
    vo.width = vo.height = cell;
    vo.center = frame.center;
    vo.radius = frame.radius;
    vo.supersample = 2;
    int y = kHeader;
    for (const std::string& view : views) {
        const ViewDef* def = nullptr;
        for (const ViewDef& d : kViews)
            if (view == d.name) def = &d;
        for (const std::string& modeName : modes) {
            const ModelViewMode mode = mode_of(modeName);
            const int key = key_height(mode);
            vo.yawDeg = def->yaw;
            vo.pitchDeg = def->pitch;
            vo.mode = mode;
            for (int side = 0; side < 2; ++side) {
                const Side& s = side == 0 ? before : after;
                ModelViewItem item;
                item.mesh = &s.mesh;
                vo.textureSizes = s.textureSizes;
                const Image picture = render_model_view({item}, vo);
                const int x = kPad + side * (cell + kPad);
                draw_over(canvas.img, picture, x, y);
                canvas.rect(x, y + cell, x + cell - 1, y + cell + kStrip + key - 1, {30, 33, 39});
                canvas.text(std::string(side == 0 ? "before" : "after") + "  " + view + "  " + modeName, x + 6,
                            y + cell + kStrip / 2, 12, {170, 178, 190}, 0, true);
                if (side == 1 && key > 0) draw_model_view_legend(canvas, mode, x + 6, y + cell + kStrip + 2);
            }
            viewList.push_back(
                Json::object({{"view", view}, {"mode", modeName}, {"yaw", def->yaw}, {"pitch", def->pitch}}));
            y += cell + kStrip + key + kPad;
        }
    }
    for (const std::string& modeName : modes)
        for (ModelViewMode m : kModes)
            if (modeName == model_view_mode_name(m) && !model_view_legend_text(m).empty())
                legends.push_back(Json::object({{"mode", modeName}, {"legend", model_view_legend_text(m)}}));

    Json result = numbers_json(before, after);
    result["views"] = viewList;
    result["legends"] = legends;
    result["picture"] =
        Json::object({{"width", canvas.img.width}, {"height", canvas.img.height}, {"cell", cell}, {"rows", rows}});
    result["note"] =
        "fileBytes is the size of the named file only (a .gltf's external .bin and textures are not counted).";
    result["$image"] = image_member(write_temporary_picture(projectDir, canvas.img, "compare"), true);
    result["nextSteps"] = Json::array(
        {"Left is before, right is after, from the same camera: a model that shrank shows smaller, not rescaled.",
         "modes [\"normals\", \"uvDensity\", \"overdraw\"] show what the shading hides (flipped or faceted normals, "
         "stretched or wasted "
         "texture, layered triangles).",
         "model.check {\"path\": ...} measures the faults a picture cannot; assets.optimize_report says what each file "
         "costs per platform."});
    return result;
}

}  // namespace

}  // namespace fa::assets_detail

namespace fa {

std::map<std::string, std::pair<int, int>> model_texture_sizes(const std::string& projectDir, const MeshData& mesh) {
    std::map<std::string, std::pair<int, int>> out;
    std::set<std::string> tried;
    ImportLimits limits;
    try {
        limits = assets_detail::project_import_limits(projectDir);
    } catch (const CommandError&) {
        limits = ImportLimits{};
    }
    for (const MeshSubmesh& sm : mesh.submeshes) {
        const std::string& t = sm.material.texture;
        if (t.empty() || starts_with(t, "embedded:") || tried.size() >= assets_detail::kMaxTextures ||
            !tried.insert(t).second)
            continue;
        auto norm = fs::normalize_checked(t);
        if (!norm.ok() || norm->empty()) continue;
        std::filesystem::path file;
        try {
            file = assets_detail::project_file(projectDir, *norm);
        } catch (const CommandError&) {
            continue;
        }
        std::error_code ec;
        if (!std::filesystem::is_regular_file(file, ec)) continue;
        const std::uint64_t size = std::filesystem::file_size(file, ec);
        if (ec || size > assets_detail::kMaxTextureFileBytes) continue;
        // The size is in the header: read the first 256 KB, not the picture (a JPEG with a big thumbnail in its metadata
        // needs the whole file).
        auto bytes = tooling_detail::read_prefix(file, assets_detail::kHeaderBytes);
        if (!bytes) continue;
        auto dims = image_size(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size());
        if (!dims.ok() && size > bytes->size()) {
            bytes = tooling_detail::read_file(file);
            if (!bytes) continue;
            dims = image_size(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size());
        }
        if (!dims.ok() || dims->width <= 0 || dims->height <= 0) continue;
        // A picture over the project's limits is not decoded by the engine either: leave it unsized, never drawn at a size
        // that would not load.
        if (!check_image_size(limits, dims->width, dims->height, *norm).ok()) continue;
        out[t] = {dims->width, dims->height};
    }
    return out;
}

const char* model_view_mode_name(ModelViewMode mode) {
    switch (mode) {
        case ModelViewMode::Normals: return "normals";
        case ModelViewMode::UvDensity: return "uvDensity";
        case ModelViewMode::Overdraw: return "overdraw";
        case ModelViewMode::Shaded: break;
    }
    return "shaded";
}

std::string model_view_legend_text(ModelViewMode mode) {
    switch (mode) {
        case ModelViewMode::UvDensity:
            return "texels of the base colour texture per pixel, target 1: blue 1/4 or less (blurry), green 1, red 4 "
                   "or more "
                   "(shimmers, wastes memory); magenta and grey checker: no texture coordinates; plain grey: no "
                   "texture";
        case ModelViewMode::Overdraw:
            return "triangles covering each pixel, hidden ones included: dark blue 1, green 2, yellow 4, red 8 or "
                   "more; black: none";
        case ModelViewMode::Normals:
            return "world normal as colour: red = x, green = y, blue = z, each from -1 (dark) to 1 (bright); a surface "
                   "facing up is green";
        case ModelViewMode::Shaded: break;
    }
    return "";
}

std::vector<ModelViewSwatch> model_view_legend_swatches(ModelViewMode mode) {
    std::vector<ModelViewSwatch> out;
    if (mode == ModelViewMode::UvDensity) {
        const char* labels[] = {".25", ".5", "1", "2", "4"};
        for (int k = 0; k < 5; ++k) out.push_back({model_view_density_color(k / 4.0), labels[k]});
    } else if (mode == ModelViewMode::Overdraw) {
        const char* labels[] = {"1", "2", "4", "8+"};
        for (int k = 0; k < 4; ++k) out.push_back({model_view_heat_color(k / 3.0), labels[k]});
    }
    return out;
}

Result<ModelCompareSides> load_compare_sides(const std::string& projectDir, const std::string& before,
                                             const std::string& after, bool projectRootHeld) {
    struct Held {
        bool saved = assets_detail::tl_project_root_held;
        explicit Held(bool on) { assets_detail::tl_project_root_held = on; }
        ~Held() { assets_detail::tl_project_root_held = saved; }
    } held(projectRootHeld);
    try {
        return assets_detail::load_sides_checked(projectDir, Json::object({{"before", before}, {"after", after}}),
                                                 false);
    } catch (const CommandError& e) {
        return Error{e.what(), e.hint};
    }
}

Json model_compare_numbers(const ModelCompareSides& sides) {
    return assets_detail::numbers_json(sides.before, sides.after);
}

}  // namespace fa

namespace fa::assets_detail {

int draw_model_view_legend(Canvas& canvas, ModelViewMode mode, int x, int y) {
    if (mode != ModelViewMode::UvDensity && mode != ModelViewMode::Overdraw) return 0;
    const std::vector<ModelViewSwatch> swatches = model_view_legend_swatches(mode);
    const int n = int(swatches.size());
    for (int k = 0; k < n; ++k) {
        const Color c = swatches[std::size_t(k)].color;
        const Rgb rgb{std::uint8_t(c.r * 255 + 0.5f), std::uint8_t(c.g * 255 + 0.5f), std::uint8_t(c.b * 255 + 0.5f)};
        const int x0 = x + k * 26;
        canvas.rect(x0, y, x0 + 23, y + 11, rgb);
        const bool dark = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b < 0.4;
        canvas.text(swatches[std::size_t(k)].label, x0 + 12, y + 6, 10, dark ? Rgb{255, 255, 255} : Rgb{0, 0, 0}, 1,
                    true);
    }
    return n * 26;
}

void register_compare_models_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = true;
    info.summary = "Compare two models (an original and its LOD, simplified or compressed copy) as one picture, before "
                   "on the left and "
                   "after on the right from the same camera, with triangles, vertices, materials, file bytes, bounds "
                   "and what changed.";
    info.description =
        "Loads `before` and `after` (a .glb, .gltf or .model.json each; a .glb that uses KHR_mesh_quantization or "
        "EXT_meshopt_compression is decoded as the game reads it) and draws them with the software renderer (no "
        "graphics device, the "
        "same pixels everywhere). One camera frames the union of both bounds, so a smaller model looks smaller. "
        "Example: "
        "{\"before\":\"assets/models/tree.glb\",\"after\":\"assets/models/tree.lod1.glb\"}. Docs: "
        "docs/modeling/MODELING_GAME.md, \"Comparing a model before and after\"." FA_COMMAND_DETAILS
        "A row per `views` x "
        "`modes`: `views` are three_quarter (default), front, right, back, left, top; `modes` are shaded (default), "
        "normals (the "
        "world normal as colour), uvDensity (texels per pixel of the base colour texture against a target of 1: blue "
        "1/4 or less, "
        "green 1, red 4 or more; magenta and grey checker without texture coordinates, grey without a texture) and "
        "overdraw (triangles "
        "covering each pixel: dark blue 1, green 2, yellow 4, red 8 or more), the colour scales of render.debug_view. "
        "The result "
        "has `before` and `after` ({triangles, vertices, materials, fileBytes, bounds}) and `differences` (bytesSaved, "
        "bytesSavedPercent, triangleRatio, vertexRatio, trianglesRemoved, boundsDelta); fileBytes is the named file "
        "alone, and bytesSaved and bytesSavedPercent are null when a side is a *.model.json (its size is the "
        "recipe's). The "
        "picture is returned as $image in a temporary file. Nothing in the project changes. With views and modes: "
        "{\"before\":\"assets/models/tree.glb\",\"after\":\"assets/models/"
        "tree.lod1.glb\",\"views\":[\"front\",\"top\"],"
        "\"modes\":[\"shaded\",\"overdraw\"]}. A side may have up to 2,000,000 triangles (compare a LOD of a bigger "
        "model).";
    info.inputSchema =
        Json::parse(R"({"type":"object","additionalProperties":false,"required":["before","after"],"properties":{
        "before":{"type":"string","x-fa-path":"read","description":"The original model: a project-relative .glb, .gltf or .model.json."},
        "after":{"type":"string","x-fa-path":"read","description":"The model to compare it with (a LOD, a simplified or compressed copy): a project-relative .glb, .gltf or .model.json."},
        "views":{"type":"array","minItems":1,"items":{"type":"string","enum":["three_quarter","front","right","back","left","top"]},"description":"The sides to draw, one row each (with modes: at most 12 pictures). Default [\"three_quarter\"]."},
        "modes":{"type":"array","minItems":1,"items":{"type":"string","enum":["shaded","normals","uvDensity","overdraw"]},"description":"What to paint: shaded (default), normals, uvDensity or overdraw."},
        "size":{"type":"integer","minimum":96,"maximum":512,"default":256,"description":"Pixels per side of each picture."}}})");
    registry.add(info, [projectDir](const Json& args) {
        return compare_models(projectDir, args.is_null() ? Json::object() : args);
    });
    declare_command_capabilities(registry, {{kCommand, capability_sets::reads()}});
}

}  // namespace fa::assets_detail
