// voxel.bake: a voxel document (`*.voxel.json`, fa/scene/voxel_doc.h) into a model asset: the .glb, the palette picture, the LOD files, the
// collider hint, and their provenance and recipe in assets.json. The file layout and the rules are in fa/tooling/voxel_bake.h.
#include "fa/tooling/voxel_bake.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_game_ready.h"
#include "fa/scene/voxel_doc.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;
using assets_detail::ProjectRootGuard;

constexpr const char* kCommand = "voxel.bake";
constexpr const char* kExample = "assets/voxels/tree.voxel.json";

std::string normalized(const std::string& rel) {
    auto norm = fs::normalize_checked(rel);
    return norm.ok() && !norm->empty() ? *norm : rel;
}

std::string stem_of(const std::string& rel) {
    const std::string n = normalized(rel);
    if (ends_with(to_lower(n), kVoxelDocSuffix)) return n.substr(0, n.size() - std::strlen(kVoxelDocSuffix));
    const auto dot = n.rfind('.');
    return dot == std::string::npos ? n : n.substr(0, dot);
}

Json manifest_entry(const std::string& projectDir, const std::string& rel) {
    ProjectRootGuard root(projectDir);
    return assets::entry(rel);
}

double round5(double v) { return std::round(v * 100000.0) / 100000.0; }

Json vec_json(Vec3 v) { return Json::array({round5(v.x), round5(v.y), round5(v.z)}); }

// ---- the options as JSON (the command's arguments and the recipe's) ----

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    assets_detail::arg_error(kCommand, pointer, what, hint);
}

int int_option(const Json& a, const char* key, int lo, int hi, int dflt) {
    if (!a.contains(key) || a[key].is_null()) return dflt;
    const Json& v = a[key];
    const std::string pointer = std::string("/") + key;
    if (!v.is_number_integer())
        bad(pointer, "expected a whole number from " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Write an integer, e.g. " + std::to_string(lo) + ".");
    const long long n = v.get<long long>();
    if (n < lo || n > hi)
        bad(pointer, "is " + std::to_string(n) + ", outside " + std::to_string(lo) + " to " + std::to_string(hi) + ".",
            "Write a value from " + std::to_string(lo) + " to " + std::to_string(hi) + ".");
    return int(n);
}

std::optional<bool> bool_option(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return std::nullopt;
    if (!a[key].is_boolean()) bad(std::string("/") + key, "expected true or false.", "Write true or false.");
    return a[key].get<bool>();
}

// The options of the arguments `a` (checked, with JSON pointers; throws CommandError). `dryRun`, `overwrite` come along.
VoxelBakeOptions options_of(const Json& a) {
    assets_detail::check_arg_keys(kCommand, a, "",
                                  {"path", "frame", "layers", "smooth", "smoothing", "ambientOcclusion", "lods",
                                   "voxelSize", "dryRun", "overwrite"});
    VoxelBakeOptions o;
    o.frame = int_option(a, "frame", 0, kVoxelMaxFrames - 1, 0);
    if (a.contains("layers") && !a["layers"].is_null()) {
        const Json& l = a["layers"];
        if (!l.is_array() || l.empty())
            bad("/layers", "expected a non-empty list of layer names or indexes.",
                "Example: [\"body\", 2]. Leave `layers` out to bake the visible layers.");
        for (std::size_t i = 0; i < l.size(); ++i) {
            if (l[i].is_string())
                o.layers.push_back(l[i].get<std::string>());
            else if (l[i].is_number_integer() && l[i].get<long long>() >= 0 && l[i].get<long long>() < kVoxelMaxLayers)
                o.layers.push_back(std::to_string(l[i].get<long long>()));
            else
                bad("/layers/" + std::to_string(i), "expected a layer name or a layer index.",
                    "Write the name of the layer (voxel.info lists them) or its index counted from 0.");
        }
    }
    o.smooth = bool_option(a, "smooth").value_or(false);
    o.ambientOcclusion = bool_option(a, "ambientOcclusion");
    if (a.contains("smoothing") && !a["smoothing"].is_null() && !o.smooth)
        bad("/smoothing", "only applies to a smooth mesh, and `smooth` is not true.",
            "Add \"smooth\": true, or remove `smoothing`.");
    if (o.smooth && o.ambientOcclusion.value_or(false))
        bad("/ambientOcclusion", "a smooth mesh bakes no ambient occlusion, and `smooth` is true.",
            "Remove `ambientOcclusion` (or write false), or bake the blocky mesh with \"smooth\": false.");
    o.smoothing = int_option(a, "smoothing", 0, 2, 1);
    o.lods = int_option(a, "lods", 0, 7, 0);
    if (a.contains("voxelSize") && !a["voxelSize"].is_null()) {
        if (!a["voxelSize"].is_number() || !(a["voxelSize"].get<double>() >= 0.0001) ||
            !(a["voxelSize"].get<double>() <= 1000.0))
            bad("/voxelSize", "expected a number from 0.0001 to 1000 (world units per cell).",
                "Leave it out to use the document's voxelSize.");
        o.voxelSize = a["voxelSize"].get<double>();
    }
    o.overwrite = bool_option(a, "overwrite").value_or(false);
    o.dryRun = bool_option(a, "dryRun").value_or(false);
    return o;
}

// The recipe's arguments: every option resolved, so the same call makes the same bytes again.
Json recipe_args_of(const std::string& rel, const VoxelBakeOptions& o) {
    Json a = Json::object({{"path", rel}, {"frame", o.frame}, {"smooth", o.smooth}, {"lods", o.lods}});
    a["ambientOcclusion"] = o.ambientOcclusion.value_or(!o.smooth);
    if (o.smooth) a["smoothing"] = o.smoothing;
    if (!o.layers.empty()) {
        Json l = Json::array();
        for (const std::string& n : o.layers) l.push_back(n);
        a["layers"] = l;
    }
    if (o.voxelSize) a["voxelSize"] = *o.voxelSize;
    return a;
}

// The options the last bake of `rel` recorded, or none (no recipe of this command for this document, or arguments that no longer parse).
std::optional<VoxelBakeOptions> recorded_options(const std::string& projectDir, const std::string& rel,
                                                 const std::string& output) {
    const Json recipe = assets_detail::recipe_of(manifest_entry(projectDir, output));
    if (!recipe.is_object() || recipe.value("command", std::string()) != kCommand) return std::nullopt;
    const auto it = recipe.find("args");
    if (it == recipe.end() || !it->is_object() || it->value("path", std::string()) != rel) return std::nullopt;
    try {
        return options_of(*it);
    } catch (const CommandError&) {
        return std::nullopt;
    }
}

// ---- the document ----

Result<std::shared_ptr<const VoxelDoc>> load_doc(const std::string& projectDir, const std::string& rel) {
    ProjectRootGuard root(projectDir);
    return load_voxel_doc(rel);
}

// The layers `options` selects, as indexes in document order.
Result<std::vector<std::size_t>> chosen_layers(const VoxelDoc& doc, const VoxelBakeOptions& options) {
    std::vector<std::size_t> out;
    if (options.layers.empty()) {
        for (std::size_t i = 0; i < doc.layers.size(); ++i)
            if (doc.layers[i].visible) out.push_back(i);
        if (out.empty())
            return make_error("every layer of the document is hidden, so there is nothing to bake.",
                              "Show a layer, or name the layers to bake: {\"layers\": [\"" + doc.layers[0].name +
                                  "\"]}.");
        return out;
    }
    std::vector<std::string> names;
    for (const VoxelLayer& l : doc.layers) names.push_back(l.name);
    std::set<std::size_t> seen;
    for (std::size_t k = 0; k < options.layers.size(); ++k) {
        const std::string& want = options.layers[k];
        std::size_t index = doc.layers.size();
        for (std::size_t i = 0; i < doc.layers.size(); ++i)
            if (doc.layers[i].name == want) index = i;
        if (index == doc.layers.size() && !want.empty() &&
            std::all_of(want.begin(), want.end(), [](char c) { return c >= '0' && c <= '9'; }) && want.size() < 6)
            index = std::size_t(std::stoul(want));
        if (index >= doc.layers.size())
            return make_error("/layers/" + std::to_string(k) + ": the document has no layer '" + want + "'.",
                              did_you_mean(want, names) + " Layers: " + join(names, ", ") + " (indexes 0 to " +
                                  std::to_string(doc.layers.size() - 1) + ").");
        if (!seen.insert(index).second)
            return make_error("/layers/" + std::to_string(k) + ": layer '" + doc.layers[index].name +
                                  "' is listed twice.",
                              "List every layer once.");
    }
    out.assign(seen.begin(), seen.end());
    return out;
}

// The chosen layers drawn into one grid: a later layer wins where it is not empty.
VoxelGrid flatten(const VoxelDoc& doc, int frame, const std::vector<std::size_t>& layers) {
    VoxelGrid g(doc.size.x, doc.size.y, doc.size.z);
    for (std::size_t l : layers) {
        const VoxelGrid& src = doc.grid(std::size_t(frame), l);
        const std::size_t n = std::min(src.cells.size(), g.cells.size());
        for (std::size_t i = 0; i < n; ++i)
            if (src.cells[i]) g.cells[i] = src.cells[i];
    }
    return g;
}

// The palette picture: 16 x 16, entry i at pixel (i % 16, i / 16); pixel 0 stays transparent.
std::vector<std::uint8_t> palette_png(const VoxelDoc& doc) {
    Image img;
    img.width = img.height = kVoxelPaletteTexels;
    img.rgba.assign(std::size_t(img.width) * img.height * 4, 0);
    for (int i = 1; i < 256; ++i) {
        const VoxelColor& c = doc.palette[std::size_t(i)];
        std::uint8_t* p = &img.rgba[std::size_t(i) * 4];
        p[0] = c.r;
        p[1] = c.g;
        p[2] = c.b;
        p[3] = c.a;
    }
    return encode_png(img);
}

// What one submesh of the model looks like: the palette entries that share it.
struct MaterialGroup {
    VoxelMaterial material;
    bool alpha = false;  // a palette colour with alpha below 255
    friend bool operator==(const MaterialGroup&, const MaterialGroup&) = default;
};

MeshMaterial material_of(const MaterialGroup& g, const std::string& name, const std::string& texture) {
    MeshMaterial m;
    m.name = name;
    m.texture = texture;
    m.color = Color{1, 1, 1, 1.0f - g.material.transparency};
    m.roughness = g.material.roughness;
    m.metallic = g.material.metalness;
    m.blend = g.alpha || g.material.transparency > 0;
    return m;
}

// ModelMesh (one part per material group) to the MeshData mesh_to_glb writes: triangles sorted by part (a stable counting sort), one submesh
// per part that has triangles.
Result<MeshData> to_mesh_data(const ModelMesh& mesh, const std::vector<MaterialGroup>& groups,
                              const std::string& texture) {
    const std::size_t parts = groups.size();
    std::vector<std::size_t> counts(parts, 0);
    for (std::uint32_t p : mesh.triParts) ++counts[std::min<std::size_t>(p, parts - 1)];
    std::vector<std::size_t> start(parts, 0);
    for (std::size_t g = 1; g < parts; ++g) start[g] = start[g - 1] + counts[g - 1];
    MeshInput in;
    in.positions.reserve(mesh.vertex_count() * 3);
    for (const Vec3& p : mesh.positions) in.positions.insert(in.positions.end(), {p.x, p.y, p.z});
    for (const Vec3& n : mesh.normals) in.normals.insert(in.normals.end(), {n.x, n.y, n.z});
    for (const Vec2& t : mesh.uvs) in.uvs.insert(in.uvs.end(), {t.x, t.y});
    for (const Vec4& c : mesh.colors) in.colors.insert(in.colors.end(), {c.x, c.y, c.z, c.w});
    in.indices.resize(mesh.indices.size());
    std::vector<std::size_t> next = start;
    for (std::size_t t = 0; t < mesh.triangle_count(); ++t) {
        const std::size_t g = std::min<std::size_t>(mesh.triParts[t], parts - 1);
        const std::size_t at = next[g]++ * 3;
        for (int k = 0; k < 3; ++k) in.indices[at + std::size_t(k)] = mesh.indices[t * 3 + std::size_t(k)];
    }
    in.hasIndices = true;
    for (std::size_t g = 0; g < parts; ++g) {
        if (counts[g] == 0) continue;
        MeshSubmesh sm;
        sm.start = std::uint32_t(start[g] * 3);
        sm.count = std::uint32_t(counts[g] * 3);
        sm.material = material_of(groups[g], parts == 1 ? "voxel" : "voxel_" + std::to_string(g + 1), texture);
        in.submeshes.push_back(sm);
    }
    auto data = build_mesh_data(in);
    if (!data.ok()) return data.error();
    return std::move(*data);
}

// Whether the manifest entry `entry` records a voxel.bake of the document `rel`.
bool baked_from(const Json& entry, const std::string& rel) {
    const Json recipe = assets_detail::recipe_of(entry);
    if (!recipe.is_object() || recipe.value("command", std::string()) != kCommand) return false;
    const auto args = recipe.find("args");
    return args != recipe.end() && args->is_object() && args->value("path", std::string()) == rel;
}

bool is_regular(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_regular_file(p, ec);
}

}  // namespace

// ---- paths and status ----

std::string voxel_document_output(const std::string& rel) { return stem_of(rel) + ".glb"; }
std::string voxel_palette_output(const std::string& rel) { return stem_of(rel) + ".palette.png"; }
std::string voxel_lod_output(const std::string& rel, int level) {
    return stem_of(rel) + ".lod" + std::to_string(level) + ".glb";
}

const char* voxel_bake_state_name(VoxelBakeState state) {
    switch (state) {
        case VoxelBakeState::Fresh: return "fresh";
        case VoxelBakeState::Missing: return "missing";
        case VoxelBakeState::Stale: return "stale";
        case VoxelBakeState::Unrecorded: return "unrecorded";
        case VoxelBakeState::Broken: return "broken";
    }
    return "";
}

VoxelBakeStatus voxel_bake_status(const std::string& projectDir, const std::string& docPath) {
    VoxelBakeStatus status;
    const std::string rel = normalized(docPath);
    auto doc = load_doc(projectDir, rel);
    if (!doc.ok()) {
        status.state = VoxelBakeState::Broken;
        status.reason = doc.error().message;
        status.hint = doc.error().hint;
        return status;
    }
    status.output = voxel_document_output(rel);
    status.recorded = baked_from(manifest_entry(projectDir, status.output), rel);
    auto file = resolve_project_path(projectDir, status.output);
    if (!file.ok() || !is_regular(*file)) {
        status.state = VoxelBakeState::Missing;
        status.reason = "'" + status.output + "' has not been baked yet.";
        return status;
    }
    // the files the last bake made with it (palette picture, LODs) and the picture every bake makes
    std::set<std::string> extras = {voxel_palette_output(rel)};
    const Json recorded = manifest_entry(projectDir, status.output);
    const Json list = recorded.is_object() && recorded.value("provenance", Json()).is_object()
                          ? recorded["provenance"].value("extras", Json())
                          : Json();
    if (list.is_array())
        for (const Json& e : list)
            if (e.is_string()) extras.insert(e.get<std::string>());
    for (const std::string& e : extras) {
        auto path = resolve_project_path(projectDir, e);
        if (!path.ok() || !is_regular(*path)) {
            status.state = VoxelBakeState::Missing;
            status.reason = "'" + e + "' (made with '" + status.output + "') has not been baked yet.";
            return status;
        }
    }
    const Json recipe = assets_detail::recipe_of(recorded);
    const auto args = recipe.is_object() ? recipe.find("args") : recipe.end();
    if (recipe.is_null() || recipe.value("command", std::string()) != kCommand || args == recipe.end() ||
        !args->is_object() || args->value("path", std::string()) != rel) {
        status.state = VoxelBakeState::Unrecorded;
        status.reason = "'" + status.output + "' exists, but assets.json does not say it was baked from '" + rel + "'.";
        return status;
    }
    const assets_detail::RecipeCheck check = assets_detail::check_recipe(projectDir, recipe);
    if (!check.changed.empty() || !check.missing.empty()) {
        status.state = VoxelBakeState::Stale;
        status.reason = !check.changed.empty() ? "changed since the bake: " + join(check.changed, ", ")
                                               : "no longer readable: " + join(check.missing, ", ");
        return status;
    }
    status.state = VoxelBakeState::Fresh;
    status.reason = "'" + status.output + "' matches the document.";
    return status;
}

// ---- the bake ----

Result<VoxelBakeResult> bake_voxel_document(const std::string& projectDir, const std::string& relIn,
                                            const VoxelBakeOptions& given) {
    const std::string rel = normalized(relIn);
    if (!ends_with(to_lower(rel), kVoxelDocSuffix))
        return make_error("'" + rel + "' is not a voxel document (its name must end in " + kVoxelDocSuffix + ").",
                          std::string("Name it like \"") + kExample + "\".");
    auto loaded = load_doc(projectDir, rel);
    if (!loaded.ok()) return make_error(loaded.error().message, loaded.error().hint);
    const VoxelDoc& doc = **loaded;

    VoxelBakeOptions options = given;
    VoxelBakeResult result;
    result.document = rel;
    result.output = voxel_document_output(rel);
    result.palette = voxel_palette_output(rel);
    result.dryRun = options.dryRun;
    if (options.keepRecorded) {
        if (auto r = recorded_options(projectDir, rel, result.output)) {
            r->overwrite = options.overwrite;
            r->dryRun = options.dryRun;
            options = std::move(*r);
        }
    }
    if (!starts_with(result.output, "assets/"))
        return make_error(rel + ": the model would be written to '" + result.output + "', outside assets/.",
                          std::string("Keep the document under assets/, e.g. \"") + kExample + "\".");
    if (options.frame < 0 || std::size_t(options.frame) >= doc.frames.size())
        return make_error(rel + ": /frame: the document has " + std::to_string(doc.frames.size()) + " frame" +
                              (doc.frames.size() == 1 ? "" : "s") + " (0 to " + std::to_string(doc.frames.size() - 1) +
                              "), not frame " + std::to_string(options.frame) + ".",
                          "Bake an existing frame, e.g. {\"frame\": 0}.");
    auto layers = chosen_layers(doc, options);
    if (!layers.ok()) return make_error(rel + ": " + layers.error().message, layers.error().hint);
    for (std::size_t l : *layers) result.layers.push_back(doc.layers[l].name);
    result.frame = options.frame;
    result.voxelSize = options.voxelSize ? *options.voxelSize : double(doc.voxelSize);
    VoxelGrid grid = flatten(doc, options.frame, *layers);
    if (grid.filled() == 0)
        return make_error(rel + ": frame " + std::to_string(options.frame) + " has no cells in the layers " +
                              join(result.layers, ", ") + ", so there is nothing to mesh.",
                          "Add cells (voxel.box, voxel.set), or bake another frame or other layers.");

    // the palette entries a model with these cells uses decide the submeshes: one per distinct material
    std::vector<MaterialGroup> groups;
    std::array<std::uint8_t, 256> partOf{};
    std::vector<std::string> emissiveEntries;
    {
        std::array<bool, 256> used{};
        for (std::uint8_t c : grid.cells) used[c] = true;
        for (int i = 1; i < 256; ++i) {
            if (!used[std::size_t(i)]) continue;
            MaterialGroup g{doc.materials[std::size_t(i)], doc.palette[std::size_t(i)].a < 255};
            if (g.material.emissive > 0) emissiveEntries.push_back(std::to_string(i));
            g.material.emissive = 0;  // not baked, so it does not split submeshes
            auto at = std::find(groups.begin(), groups.end(), g);
            if (at == groups.end()) {
                groups.push_back(g);
                at = groups.end() - 1;
            }
            partOf[std::size_t(i)] = std::uint8_t(at - groups.begin());
        }
    }
    if (!emissiveEntries.empty())
        result.warnings.push_back(
            "Palette entries " + join(emissiveEntries, ", ") +
            " have emissive light, which the baked model does not carry (the palette picture is its "
            "only colour).");
    if (groups.empty()) groups.push_back({});

    VoxelMeshOptions mo;
    mo.voxelSize = float(result.voxelSize);
    mo.origin = doc.pivot;
    mo.ambientOcclusion = options.ambientOcclusion.value_or(!options.smooth);
    mo.smoothing = options.smoothing;
    mo.partOf = partOf;
    std::vector<ModelMesh> meshes;
    if (!options.smooth) {
        auto m = voxel_mesh_lods(grid, mo, options.lods + 1);
        if (!m.ok()) return make_error(rel + ": " + m.error().message, m.error().hint);
        meshes = std::move(*m);
    } else {
        auto m = voxel_mesh_smooth(grid, mo);
        if (!m.ok()) return make_error(rel + ": " + m.error().message, m.error().hint);
        meshes.push_back(std::move(*m));
        VoxelGrid g = grid;
        VoxelMeshOptions o = mo;
        for (int n = 1; n <= options.lods; ++n) {
            auto d = voxel_downsample(g, 2);
            if (!d.ok()) return make_error(rel + ": " + d.error().message, d.error().hint);
            g = std::move(*d);
            o.voxelSize *= 2;
            o.origin = {o.origin.x / 2, o.origin.y / 2, o.origin.z / 2};
            auto m2 = voxel_mesh_smooth(g, o);
            if (!m2.ok()) return make_error(rel + ": " + m2.error().message, m2.error().hint);
            meshes.push_back(std::move(*m2));
        }
    }
    if (meshes[0].empty())
        return make_error(rel + ": the mesh of frame " + std::to_string(options.frame) + " has no triangles.",
                          options.smooth ? "A smooth mesh drops features thinner than two cells: set \"smoothing\": 0, "
                                           "or bake the blocky mesh."
                                         : "Add cells to the layers being baked.");
    auto full = to_mesh_data(meshes[0], groups, result.palette);
    if (!full.ok()) return make_error(rel + ": " + full.error().message, full.error().hint);
    result.vertices = full->vertex_count();
    result.triangles = full->triangle_count();
    result.bmin = full->bmin;
    result.bmax = full->bmax;

    std::vector<std::pair<std::string, std::vector<std::uint8_t>>> files;  // the extras: path, bytes
    files.emplace_back(result.palette, palette_png(doc));
    ModelLodSpec lodSpec;
    for (std::size_t n = 1; n < meshes.size(); ++n) {
        if (meshes[n].empty()) {
            result.warnings.push_back("LOD" + std::to_string(n) +
                                      " and the levels after it have no triangles (the model is too " +
                                      "small to halve " + std::to_string(n) + " times), so " +
                                      std::to_string(meshes.size() - n) + " LOD file(s) were not made.");
            break;
        }
        const std::string path = voxel_lod_output(rel, int(n));
        auto data = to_mesh_data(meshes[n], groups, result.palette);
        if (!data.ok())
            return make_error(rel + ": LOD" + std::to_string(n) + ": " + data.error().message, data.error().hint);
        auto bytes = mesh_to_glb(*data, path);
        if (!bytes.ok())
            return make_error(rel + ": cannot write '" + path + "': " + bytes.error().message, bytes.error().hint);
        VoxelBakeLod lod;
        lod.file = path;
        lod.level = int(n);
        lod.triangles = data->triangle_count();
        lod.distance = round5(model_lod_distance(*full, n, lodSpec));
        result.lods.push_back(lod);
        files.emplace_back(path, std::move(*bytes));
    }
    auto bytes = mesh_to_glb(*full, result.output);
    if (!bytes.ok())
        return make_error(rel + ": cannot write '" + result.output + "': " + bytes.error().message, bytes.error().hint);
    result.sha256 = sha256_hex(bytes->data(), bytes->size());
    result.bytes = bytes->size();
    for (const auto& f : files) result.extras.push_back(f.first);

    // what to put in a MeshRenderer
    result.meshRenderer = Json::object({{"mesh", result.output}});
    if (!result.lods.empty()) {
        Json lodList = Json::array();
        for (const VoxelBakeLod& l : result.lods)
            lodList.push_back(Json::object({{"mesh", l.file}, {"distance", l.distance}}));
        result.meshRenderer["lods"] = lodList;
    }

    // the collider hint: the greedy box cover of the same cells, and a box around the model
    if (auto cover = voxel_box_cover(grid); cover.ok()) {
        result.boxCount = cover->size();
        Json boxes = Json::array();
        const double vs = result.voxelSize;
        for (std::size_t i = 0; i < cover->size() && i < kVoxelBakeMaxListedBoxes; ++i) {
            const VoxelBox& b = (*cover)[i];
            const Vec3 mn{float((b.min.x - doc.pivot.x) * vs), float((b.min.y - doc.pivot.y) * vs),
                          float((b.min.z - doc.pivot.z) * vs)};
            const Vec3 size{float((b.max.x - b.min.x + 1) * vs), float((b.max.y - b.min.y + 1) * vs),
                            float((b.max.z - b.min.z + 1) * vs)};
            boxes.push_back(Json::object({{"min", vec_json(mn)}, {"size", vec_json(size)}}));
        }
        const Vec3 size{result.bmax.x - result.bmin.x, result.bmax.y - result.bmin.y, result.bmax.z - result.bmin.z};
        const Vec3 centre{(result.bmax.x + result.bmin.x) / 2, (result.bmax.y + result.bmin.y) / 2,
                          (result.bmax.z + result.bmin.z) / 2};
        result.collider = Json::object(
            {{"boxCount", result.boxCount},
             {"boxes", boxes},
             {"truncated", result.boxCount > kVoxelBakeMaxListedBoxes},
             {"suggested", Json::object({{"shape", "box"}, {"size", vec_json(size)}, {"offset", vec_json(centre)}})}});
    } else {
        result.warnings.push_back("No collider hint: " + cover.error().message);
    }

    if (options.dryRun) return result;

    // ---- the files and their records ----
    ProjectRootGuard root(projectDir);
    auto outPath = assets_detail::project_write_path(projectDir, result.output);
    if (!outPath.ok()) return make_error(outPath.error().message, outPath.error().hint);
    std::vector<stdfs::path> extraPaths;
    for (const auto& f : files) {
        auto p = assets_detail::project_write_path(projectDir, f.first);
        if (!p.ok()) return make_error(p.error().message, p.error().hint);
        extraPaths.push_back(*p);
    }
    if (!options.overwrite) {
        std::vector<std::string> targets = {result.output};
        for (const auto& f : files) targets.push_back(f.first);
        for (std::size_t i = 0; i < targets.size(); ++i) {
            if (!is_regular(i == 0 ? *outPath : extraPaths[i - 1])) continue;
            if (!baked_from(manifest_entry(projectDir, targets[i]), rel))
                return make_error(
                    "'" + targets[i] + "' already exists and was not baked from '" + rel + "'.",
                    "Pass overwrite: true to replace it (export: run voxel.bake {path, overwrite: true} once), "
                    "or move the document so its files land elsewhere.");
        }
    }
    try {
        assets_detail::require_usable_manifest(projectDir);
        const Json previous = manifest_entry(projectDir, result.output);
        const Json previousProv = previous.is_object() ? previous.value("provenance", Json()) : Json();
        std::string err;
        const std::string_view view(reinterpret_cast<const char*>(bytes->data()), bytes->size());
        if (!assets_detail::file_holds_bytes_but_source(*outPath, view) &&
            !tooling_detail::write_file(*outPath, view, &err))
            return make_error("Cannot write '" + result.output + "': " + err, "Check that the folder is writable.");
        result.written = true;
        std::set<std::string> now;
        for (std::size_t i = 0; i < files.size(); ++i) {
            now.insert(files[i].first);
            const std::string text(reinterpret_cast<const char*>(files[i].second.data()), files[i].second.size());
            bool unchanged = false;
            if (auto old = tooling_detail::read_file(extraPaths[i])) unchanged = *old == text;
            if (!unchanged && !tooling_detail::write_file(extraPaths[i], text, &err))
                return make_error("Cannot write '" + files[i].first + "': " + err,
                                  "Check that the folder is writable.");
        }
        // the files the last bake made that this one does not (fewer LODs) are removed
        if (previousProv.is_object() && previousProv.value("extras", Json()).is_array())
            for (const Json& e : previousProv["extras"]) {
                if (!e.is_string() || now.count(e.get<std::string>())) continue;
                const std::string old = e.get<std::string>();
                if (!baked_from(manifest_entry(projectDir, old), rel)) continue;  // not ours: leave it alone
                auto path = assets_detail::project_write_path(projectDir, old);
                if (path.ok() && starts_with(old, "assets/")) {
                    std::error_code rec;
                    stdfs::remove(*path, rec);
                }
                (void)assets::update_entry(old, [](Json& en) { en = Json::object(); });
            }

        const bool madeHere =
            previousProv.is_object() && previousProv.value("provider", std::string()) == "factoria voxel.bake";
        std::string license = "CC0-1.0", author = "factoria";
        if (madeHere && previousProv.contains("license") && previousProv["license"].is_string())
            license = previousProv["license"].get<std::string>();
        if (madeHere && previousProv.contains("author") && previousProv["author"].is_string())
            author = previousProv["author"].get<std::string>();
        Json prov =
            Json::object({{"origin", "original"},
                          {"ai", false},
                          {"kind", "model3d"},
                          {"provider", "factoria voxel.bake"},
                          {"license", license},
                          {"author", author},
                          {"source", rel},
                          {"notes", std::format("Built from the voxel document '{}': frame {}, {} triangles{}.", rel,
                                                options.frame, result.triangles, options.smooth ? ", smooth" : "")},
                          {"date", assets::today()}});
        prov["recipe"] = assets_detail::make_recipe(projectDir, kCommand, recipe_args_of(rel, options), {rel});
        Json list = Json::array();
        for (const std::string& e : result.extras) list.push_back(e);
        prov["extras"] = list;
        result.provenance = prov;
        for (const std::string& e : result.extras) {
            Json extraProv = prov;
            extraProv.erase("extras");
            const bool picture = ends_with(e, ".png");
            extraProv["kind"] = picture ? "image" : "model3d";
            extraProv["notes"] =
                picture ? "The palette picture of '" + result.output + "', made from the voxel document '" + rel + "'."
                        : "A level of detail of '" + result.output + "', made from the voxel document '" + rel + "'.";
            auto done = assets::update_entry(e, [&](Json& en) {
                en.erase("analysis");
                en["provenance"] = extraProv;
            });
            if (!done.ok())
                return make_error("'" + e + "' was written, but assets.json was not updated: " + done.error().message,
                                  done.error().hint);
        }
        auto updated = assets::update_entry(result.output, [&](Json& e) {
            e.erase("analysis");
            e["provenance"] = prov;
        });
        if (!updated.ok())
            return make_error("The model was written, but assets.json was not updated: " + updated.error().message,
                              updated.error().hint);
        if (const std::uintmax_t n = assets_detail::embed_recorded_source(projectDir, result.output)) {
            result.bytes = static_cast<decltype(result.bytes)>(n);
            if (auto h = sha256_file_hex(*outPath); h.ok()) result.sha256 = *h;
        }
    } catch (const CommandError& e) {
        return make_error(e.what(), e.hint);
    }
    return result;
}

std::vector<std::string> list_voxel_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    const stdfs::path root(projectDir);
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = it->path().filename().string();
        const std::string rel = it->path().lexically_relative(root).generic_string();
        std::error_code e2;
        if (it->is_directory(e2)) {
            if ((!name.empty() && name[0] == '.') || name == "node_modules" || rel == "build")
                it.disable_recursion_pending();
            continue;
        }
        if (ends_with(to_lower(name), kVoxelDocSuffix)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

Result<std::vector<VoxelBakeResult>> bake_voxel_documents_if_needed(const std::string& projectDir) {
    std::vector<VoxelBakeResult> baked;
    for (const std::string& rel : list_voxel_documents(projectDir)) {
        // Only a document that was baked before (its .glb has a voxel.bake recipe) is made again: one that a VoxelVolume meshes at
        // run time may be huge, empty or outside assets/, and nobody asked to bake it. A document that does not load is project.validate's.
        const VoxelBakeStatus status = voxel_bake_status(projectDir, rel);
        if (!status.recorded) continue;
        if (status.state != VoxelBakeState::Stale && status.state != VoxelBakeState::Missing) continue;
        VoxelBakeOptions o;
        o.keepRecorded = true;
        o.overwrite =
            true;  // its files carry this document's recipe (checked above), so replacing them is what the bake is for
        auto r = bake_voxel_document(projectDir, rel, o);
        if (!r.ok())
            return make_error("export: " + rel + " is baked but could not be baked again: " + r.error().message,
                              r.error().hint);
        baked.push_back(std::move(*r));
    }
    return baked;
}

}  // namespace fa

// ---- the command ----

namespace fa::assets_detail {

namespace {

Json result_json(const VoxelBakeResult& r, const char* reason) {
    Json out = Json::object(
        {{"document", r.document},
         {"output", r.output},
         {"palette", r.palette},
         {"reason", reason},
         {"frame", r.frame},
         {"layers", r.layers},
         {"voxelSize", round5(r.voxelSize)},
         {"vertices", r.vertices},
         {"triangles", r.triangles},
         {"bounds",
          Json::object({{"min", vec_json(r.bmin)},
                        {"max", vec_json(r.bmax)},
                        {"size", vec_json({r.bmax.x - r.bmin.x, r.bmax.y - r.bmin.y, r.bmax.z - r.bmin.z})}})},
         {"bytes", r.bytes},
         {"sha256", r.sha256},
         {"written", r.written},
         {"meshRenderer", r.meshRenderer},
         {"collider", r.collider}});
    Json lods = Json::array();
    for (const VoxelBakeLod& l : r.lods)
        lods.push_back(
            Json::object({{"level", l.level}, {"file", l.file}, {"triangles", l.triangles}, {"distance", l.distance}}));
    out["lods"] = lods;
    if (r.dryRun) out["dryRun"] = true;
    if (!r.warnings.empty()) out["warnings"] = r.warnings;
    return out;
}

Json prop(const char* type, const std::string& what) { return Json::object({{"type", type}, {"description", what}}); }

Json voxel_bake_command(const std::string& projectDir, const Json& a) {
    VoxelBakeOptions options = options_of(a);
    if (!a.contains("path") || !a["path"].is_string())
        bad("/path", "is required: the voxel document to bake.",
            std::string("Example: {\"path\":\"") + kExample + "\"}.");
    const std::string rel = normalized(a["path"].get<std::string>());
    if (!ends_with(to_lower(rel), kVoxelDocSuffix))
        bad("/path", "'" + rel + "' is not a voxel document (its name must end in " + kVoxelDocSuffix + ").",
            std::string("Example: \"") + kExample + "\".");
    std::error_code ec;
    if (!stdfs::is_regular_file(project_file(projectDir, rel), ec)) {
        const std::vector<std::string> all = list_voxel_documents(projectDir);
        fail("not_found", "/path: '" + rel + "' does not exist.",
             all.empty() ? "voxel.create {\"path\":\"" + std::string(kExample) + "\"} makes a voxel document."
                         : did_you_mean(rel, all) + " Voxel documents: " + join(all, ", ") + ".");
    }
    const VoxelBakeStatus status = voxel_bake_status(projectDir, rel);
    if (status.state == VoxelBakeState::Broken) fail("invalid_document", status.reason, status.hint);
    auto baked = bake_voxel_document(projectDir, rel, options);
    if (!baked.ok()) fail("failed", baked.error().message, baked.error().hint);
    Json result = result_json(*baked, voxel_bake_state_name(status.state));
    Json steps = Json::array();
    if (options.dryRun)
        steps.push_back("Nothing was written. Call voxel.bake again without dryRun to write " + baked->output + ".");
    else
        steps.push_back(
            "Use '" + baked->output +
            "' as the `mesh` of a MeshRenderer (result.meshRenderer has its `lods`) and "
            "draw it with the palette picture the .glb already references; result.collider lists the boxes of "
            "the cells for a Collider3D.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_voxel_bake_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "voxel.bake";
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Build a voxel document (*.voxel.json) into a .glb model with a palette picture, LOD files and a "
                   "collider hint.";
    info.description = "Meshes one frame of the document and writes, next to it: <name>.glb (one submesh per distinct "
                       "palette material), "
                       "<name>.palette.png (16 x 16 pixels, palette entry i at pixel (i % 16, i / 16), pixel 0 "
                       "transparent; the .glb's uvs point at "
                       "the centres of its pixels, so use nearest or linear filtering) and, with `lods` > 0, "
                       "<name>.lod1.glb ... (each level halves "
                       "the resolution of the one before). The model's origin is the document's `pivot` cell, scaled "
                       "by the voxel size (`voxelSize` "
                       "overrides the document's), the same rule a VoxelVolume uses. By default the visible layers are "
                       "baked, as a blocky mesh with "
                       "merged faces and ambient occlusion in the vertex colours; `smooth` makes marching cubes "
                       "instead (no occlusion, features "
                       "thinner than two cells can disappear). The same document and options give the same bytes. "
                       "Options, outputs and the "
                       "recipe: docs/MODELING.md, command table (voxel.bake)." FA_COMMAND_DETAILS
                       "assets.json records provenance and the recipe (with every option), so assets.regenerate and "
                       "project.validate know when the files are stale, and "
                       "`factoria export` bakes stale documents first with the options of their last bake. A file that "
                       "nothing baked is never "
                       "replaced unless overwrite is true. The result has the triangle counts and bounds, "
                       "`meshRenderer` ({mesh, lods: [{mesh, "
                       "distance}]}) to copy into a MeshRenderer, and `collider`: the greedy box cover of the cells "
                       "(boxCount, boxes: [{min, size}] in "
                       "model units, at most 256 listed) and a suggested box Collider3D around the model. Emissive "
                       "light of a palette entry is not "
                       "baked. Example: {\"path\":\"assets/voxels/tree.voxel.json\",\"lods\":2}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"path"})},
         {"properties",
          Json::object(
              {{"path",
                assets_detail::path_property("write", "The voxel document to bake (project-relative, under assets/, "
                                                      "ending in .voxel.json).")},
               {"frame", prop("integer", "The frame to bake, 0 to the last frame of the document (default 0).")},
               {"layers",
                Json::object({{"type", "array"},
                              {"items", Json::object({{"type", Json::array({"string", "integer"})}})},
                              {"description", "Layers to bake, by name or index; later layers win where they have a "
                                              "cell. Default: the visible layers."}})},
               {"smooth", prop("boolean", "Marching cubes instead of the blocky mesh (default false).")},
               {"smoothing", prop("integer", "With `smooth`: passes of the 3 x 3 x 3 average, 0 to 2 (default 1).")},
               {"ambientOcclusion",
                prop("boolean", "Blocky only: bake ambient occlusion into the vertex colours (default "
                                "true; true with `smooth` is an error).")},
               {"lods",
                prop("integer", "LOD files besides the full mesh, 0 to 7 (default 0): each halves the resolution of "
                                "the one before.")},
               {"voxelSize",
                prop("number", "World units per cell, 0.0001 to 1000 (default: the document's voxelSize).")},
               {"dryRun",
                prop("boolean", "Mesh everything and report the counts, bounds and files, but write nothing.")},
               {"overwrite", prop("boolean", "Replace a file at an output that no voxel bake made.")}})}});
    registry.add(info, [projectDir](const Json& args) {
        return voxel_bake_command(projectDir, args.is_null() ? Json::object() : args);
    });
}

}  // namespace fa::assets_detail
