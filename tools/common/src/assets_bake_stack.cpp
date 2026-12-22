// assets.bake_stack: a voxel document (`*.voxel.json`) or a 3D model (`.glb`, `.gltf`) turned into the slice sheet of a SpriteStack (M107).
//
// No GPU: the sheet is read straight from the voxels, so the same input gives the same bytes on every machine. A model is voxelized
// first (voxelize, fa/scene/voxel_from_model.h) with `slices` cells along its height.
//
// LAYOUT. Slice k is the layer y = k of the (flattened) document, slice 0 the bottom one, and it is cell k of the sheet: `columns`
// cells per row, left to right and then top to bottom (sprite_stack_layout). A cell is sizeX x sizeZ voxels, `cellSize` pixels per voxel.
// THE VIEW IS FROM ABOVE. Voxel x runs to the right of the picture and voxel z DOWN it (+Z is the bottom row of the cell, the side of
// the model that faces the viewer: the front of a model that looks along +Z, the "south" of assets.bake_directions). A pixel is the
// palette colour of the voxel (x, k, z), straight alpha; an empty voxel is transparent (0, 0, 0, 0).
// NORMALS (`normals`): a second sheet, <out without .png>_n.png, with the same layout and size, tangent space like Sprite.normalMap:
// R, G, B = (x, y, z) of a unit normal mapped from -1..1 to 0..255 as round((v * 0.5 + 0.5) * 255), +x to the right and +y UP the
// picture (so toward voxel -z), +z out of the picture toward the viewer. The normal of a filled voxel is the normalized sum of its
// exposed faces seen in the picture: the top face (the voxel above is empty, or the voxel is in the top slice) is +z, and each side
// face whose neighbour in the slice is empty (or past the grid) adds a unit vector pointing away from the voxel: -x, +x, +y (toward
// z - 1), -y (toward z + 1). A voxel with no exposed face, or whose faces cancel out, gets (0, 0, 1). An empty voxel is the flat
// normal too, opaque (128, 128, 255, 255), so a filtered edge never blends toward black.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <map>
#include <memory>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/serialize.h"
#include "fa/scene/sprite_stack.h"
#include "fa/scene/voxel_doc.h"
#include "fa/scene/voxel_from_model.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "assets.bake_stack";
constexpr int kMaxSlices = 256;                      // SpriteStack.slices
constexpr int kMaxCellSize = 16;                     // pixels per voxel
constexpr int kMaxSheetSide = 16384;                 // pixels
constexpr std::int64_t kMaxSheetPixels = 1ll << 24;  // 16 million pixels (64 MB of RGBA) per sheet
constexpr int kDefaultModelSlices = 16;
constexpr int kDefaultMaxRowPixels = 4096;  // the default `columns` stops a row at this width

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

double round6(double v) { return std::round(v * 1e6) / 1e6; }

const std::vector<std::string> kColliders = {"auto", "box", "circle", "none"};

struct Spec {
    std::string voxel, model;
    std::string out, normalOut, prefabOut;
    int slices = 0;   // 0 = the document's height / kDefaultModelSlices
    int columns = 0;  // 0 = as many as fit a row of kDefaultMaxRowPixels
    int cellSize = 1;
    int frame = 0;
    bool normals = false;
    double pixelsPerUnit = 1;
    bool prefab = false;
    std::string collider = "auto";
    bool dryRun = false;
    bool overwrite = false;
    std::vector<std::string> notes;  // warnings about arguments that have no effect
};

std::int64_t int_arg(const Json& a, const char* key, std::int64_t lo, std::int64_t hi, std::int64_t def,
                     const std::string& hint) {
    if (!a.contains(key) || a[key].is_null()) return def;
    const Json& v = a[key];
    if (!v.is_number_integer() || v.get<long long>() < lo || v.get<long long>() > hi)
        bad(std::string("/") + key,
            std::format("expected a whole number from {} to {}, got {}.", lo, hi, describe_json_value(v)), hint);
    return v.get<long long>();
}

bool bool_arg(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return false;
    if (!a[key].is_boolean())
        bad(std::string("/") + key, "expected true or false, got " + describe_json_value(a[key]) + ".", "");
    return a[key].get<bool>();
}

std::string path_arg(const Json& a, const char* key, const char* example) {
    const Json& v = a[key];
    if (!v.is_string())
        bad(std::string("/") + key, "expected a project path as a string, got " + describe_json_value(v) + ".",
            std::string("Example: ") + example + ".");
    auto norm = fs::normalize_checked(v.get<std::string>());
    if (!norm.ok() || norm->empty())
        bad(std::string("/") + key, "'" + v.get<std::string>() + "' is not a path inside the project.",
            std::string("Use a project-relative path such as ") + example + ".");
    return *norm;
}

Spec parse_spec(const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", std::string(kCommand) + " expects an object.",
             "See the description of the command for the fields.");
    check_arg_keys(kCommand, a, "",
                   {"voxel", "model", "slices", "columns", "cellSize", "frame", "normals", "out", "prefab",
                    "pixelsPerUnit", "dryRun", "overwrite", "ai", "author", "license"});
    Spec s;
    const bool hasVoxel = a.contains("voxel") && !a["voxel"].is_null(),
               hasModel = a.contains("model") && !a["model"].is_null();
    if (hasVoxel == hasModel)
        bad(hasVoxel ? "/model" : "/voxel",
            hasVoxel ? "`voxel` and `model` are both given: a sheet is made from one source."
                     : "neither `voxel` nor `model` is given: there is nothing to bake.",
            "Pass exactly one: `voxel` (a voxel document, \"assets/voxels/crate.voxel.json\") or `model` (a glTF, "
            "\"assets/models/crate.glb\", voxelized with `slices` cells of height).");
    std::string stem;
    if (hasVoxel) {
        s.voxel = path_arg(a, "voxel", "\"assets/voxels/crate.voxel.json\"");
        if (!ends_with(to_lower(s.voxel), ".voxel.json"))
            bad("/voxel", "'" + s.voxel + "' is not a voxel document: it must end in .voxel.json.",
                "Make one with voxel.create, or give a glTF as `model`.");
        stem = s.voxel.substr(0, s.voxel.size() - 11);
    } else {
        s.model = path_arg(a, "model", "\"assets/models/crate.glb\"");
        const std::string lower = to_lower(s.model);
        if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf"))
            bad("/model", "'" + s.model + "' is not a glTF model: it must end in .glb or .gltf.",
                "Only glTF models are read; for a voxel document use `voxel`.");
        stem = s.model.substr(0, s.model.size() - (ends_with(lower, ".glb") ? 4 : 5));
    }
    const std::size_t slash = stem.find_last_of('/');
    stem = slash == std::string::npos ? stem : stem.substr(slash + 1);
    s.slices =
        int(int_arg(a, "slices", 1, kMaxSlices, 0,
                    "A SpriteStack holds 1 to 256 slices. A voxel document gives one slice per layer of its height "
                    "(leave `slices` out); a model is voxelized to this many."));
    s.columns = int(
        int_arg(a, "columns", 1, kMaxSlices, 0, "Cells per row of the sheet, 1 to 256; leave it out to fill a row."));
    s.cellSize = int(int_arg(a, "cellSize", 1, kMaxCellSize, 1, "Pixels per voxel side: 1 (default) to 16."));
    s.frame = int(int_arg(a, "frame", 0, kVoxelMaxFrames - 1, 0, "The 0-based animation frame of the document."));
    s.normals = bool_arg(a, "normals");
    s.dryRun = bool_arg(a, "dryRun");
    s.overwrite = bool_arg(a, "overwrite");
    if (a.contains("pixelsPerUnit") && !a["pixelsPerUnit"].is_null()) {
        const Json& v = a["pixelsPerUnit"];
        if (!v.is_number() || !(v.get<double>() >= 0.01) || v.get<double>() > 10000)
            bad("/pixelsPerUnit", "expected a number from 0.01 to 10000, got " + describe_json_value(v) + ".",
                "Pixels of the sheet per world unit: 1 draws a texel as one unit (a SpriteStack with no `size`), 16 "
                "suits "
                "16-pixel-per-unit pixel art.");
        s.pixelsPerUnit = v.get<double>();
    }
    s.out = a.contains("out") && !a["out"].is_null()
                ? checked_assets_png(path_arg(a, "out", "\"assets/sprites/crate.stack.png\""), kCommand, "sheet",
                                     "assets/sprites/crate.stack.png")
                : checked_assets_png("assets/sprites/" + stem + ".stack.png", kCommand, "sheet",
                                     "assets/sprites/crate.stack.png");
    if (s.normals) s.normalOut = s.out.substr(0, s.out.size() - 4) + "_n.png";
    s.prefabOut = s.out.substr(0, s.out.size() - 4) + ".prefab.json";
    if (a.contains("prefab") && !a["prefab"].is_null()) {
        const Json& v = a["prefab"];
        if (v.is_boolean()) {
            s.prefab = v.get<bool>();
        } else if (v.is_object()) {
            s.prefab = true;
            check_arg_keys(kCommand, v, "/prefab", {"collider", "out"});
            if (v.contains("collider") && !v["collider"].is_null()) {
                const std::string given = v["collider"].is_string() ? v["collider"].get<std::string>() : std::string();
                if (std::find(kColliders.begin(), kColliders.end(), given) == kColliders.end())
                    bad("/prefab/collider",
                        "expected \"auto\", \"box\", \"circle\" or \"none\", got " +
                            describe_json_value(v["collider"]) + ".",
                        (given.empty() ? std::string() : did_you_mean(given, kColliders) + " ") +
                            "auto (default) picks a circle for a round footprint and a box otherwise; none writes no "
                            "collider.");
                s.collider = given;
            }
            if (v.contains("out") && !v["out"].is_null()) {
                const std::string given = path_arg(v, "out", "\"prefabs/crate.prefab.json\"");
                if (!ends_with(to_lower(given), ".prefab.json"))
                    bad("/prefab/out", "'" + given + "' does not end in .prefab.json.",
                        "Name it like a prefab: \"prefabs/crate.prefab.json\".");
                s.prefabOut = given;
            }
        } else {
            bad("/prefab", "expected true or an object {collider, out}, got " + describe_json_value(v) + ".",
                "Example: \"prefab\": true, or \"prefab\": {\"collider\": \"box\"}.");
        }
    }
    if (!s.model.empty() && s.frame != 0)
        s.notes.push_back("`frame` " + std::to_string(s.frame) + " is ignored: a model has no animation frames.");
    if (!s.prefab && a.contains("pixelsPerUnit") && !a["pixelsPerUnit"].is_null())
        s.notes.push_back("`pixelsPerUnit` is ignored without `prefab`: only the prefab uses it.");
    return s;
}

// ---- the pixels --------------------------------------------------------------------------------------------------------------

std::uint8_t normal_byte(double v) { return std::uint8_t(std::lround((v * 0.5 + 0.5) * 255.0)); }

// The normal (encoded) of the voxel (x, k, z) of `g`; see the header comment.
std::array<std::uint8_t, 3> voxel_normal(const VoxelGrid& g, int x, int k, int z) {
    double nx = 0, ny = 0, nz = 0;
    if (g.get(x, k + 1, z) == 0) nz += 1;  // the top face (the grid's last slice has nothing above)
    if (g.get(x - 1, k, z) == 0) nx -= 1;
    if (g.get(x + 1, k, z) == 0) nx += 1;
    if (g.get(x, k, z - 1) == 0) ny += 1;  // voxel -z is up the picture
    if (g.get(x, k, z + 1) == 0) ny -= 1;
    const double len = std::sqrt(nx * nx + ny * ny + nz * nz);
    if (len == 0) return {normal_byte(0), normal_byte(0), normal_byte(1)};
    return {normal_byte(nx / len), normal_byte(ny / len), normal_byte(nz / len)};
}

struct Sheets {
    Image color, normal;
};

Sheets build_sheets(const VoxelGrid& g, const VoxelPalette& palette, int columns, int cellSize, bool normals) {
    const int cw = g.sx * cellSize, ch = g.sz * cellSize;
    const int rows = (g.sy + columns - 1) / columns;
    Sheets out;
    out.color.width = columns * cw;
    out.color.height = rows * ch;
    out.color.rgba.assign(std::size_t(out.color.width) * std::size_t(out.color.height) * 4, 0);
    if (normals) {
        out.normal.width = out.color.width;
        out.normal.height = out.color.height;
        out.normal.rgba.resize(out.color.rgba.size());
        for (std::size_t i = 0; i < out.normal.rgba.size(); i += 4) {
            out.normal.rgba[i] = normal_byte(0);
            out.normal.rgba[i + 1] = normal_byte(0);
            out.normal.rgba[i + 2] = normal_byte(1);
            out.normal.rgba[i + 3] = 255;
        }
    }
    for (int k = 0; k < g.sy; ++k) {
        const int x0 = (k % columns) * cw, y0 = (k / columns) * ch;
        for (int z = 0; z < g.sz; ++z)
            for (int x = 0; x < g.sx; ++x) {
                const std::uint8_t index = g.get(x, k, z);
                if (index == 0) continue;
                const VoxelColor c = palette[index];
                std::array<std::uint8_t, 3> n{};
                if (normals) n = voxel_normal(g, x, k, z);
                for (int dy = 0; dy < cellSize; ++dy)
                    for (int dx = 0; dx < cellSize; ++dx) {
                        const std::size_t at = (std::size_t(y0 + z * cellSize + dy) * std::size_t(out.color.width) +
                                                std::size_t(x0 + x * cellSize + dx)) *
                                               4;
                        out.color.rgba[at] = c.r;
                        out.color.rgba[at + 1] = c.g;
                        out.color.rgba[at + 2] = c.b;
                        out.color.rgba[at + 3] = c.a;
                        if (normals) {
                            out.normal.rgba[at] = n[0];
                            out.normal.rgba[at + 1] = n[1];
                            out.normal.rgba[at + 2] = n[2];
                        }
                    }
            }
    }
    return out;
}

// ---- the source --------------------------------------------------------------------------------------------------------------

struct Source {
    VoxelGrid grid;
    VoxelPalette palette{};
    double voxelSize = 0;
    std::vector<std::string> inputs;  // project files read (recorded in the recipe)
    std::vector<std::string> warnings;
};

Source read_voxel(const Spec& s) {
    auto loaded = load_voxel_doc(s.voxel);
    if (!loaded.ok()) bad("/voxel", loaded.error().message, loaded.error().hint);
    const VoxelDoc& doc = **loaded;
    if (s.frame >= int(doc.frames.size()))
        bad("/frame",
            std::format("the document has {} frame(s), so frame {} does not exist.", doc.frames.size(), s.frame),
            std::format("Use a frame from 0 to {}.", doc.frames.size() - 1));
    Source out;
    out.grid = voxel_doc_flatten(doc, s.frame);
    out.palette = doc.palette;
    out.voxelSize = doc.voxelSize;
    out.inputs.push_back(s.voxel);
    if (out.grid.sy > kMaxSlices)
        bad("/voxel",
            std::format("the document is {} voxels high, and a SpriteStack holds at most {} slices.", out.grid.sy,
                        kMaxSlices),
            "Cut it with voxel.resize, or bake a model of it with fewer slices.");
    if (s.slices != 0 && s.slices != out.grid.sy)
        bad("/slices",
            std::format("the document is {} voxels high, which is {} slices; `slices` says {}.", out.grid.sy,
                        out.grid.sy, s.slices),
            "Leave `slices` out for a voxel document (one slice per layer of height), or change its height with "
            "voxel.resize.");
    return out;
}

Source read_model(const Spec& s, const std::string& projectDir) {
    const ImportLimits limits = project_import_limits(projectDir);
    auto gltf = read_gltf_mesh(s.model, limits);
    if (!gltf.ok()) bad("/model", gltf.error().message, gltf.error().hint);
    MeshData mesh = std::move(gltf->data);
    for (const MeshSubmesh& sm : mesh.submeshes) {
        const std::string& t = sm.material.texture;
        if (t.empty()) continue;
        auto norm = fs::normalize_checked(t);
        if (fs::is_absolute(t) || !norm.ok() || norm.value() != t)
            bad("/model", "the model names the texture '" + t + "', which is not a normalized path inside the project.",
                "Fix the texture path in the model (re-export it with its textures next to it, inside the project).");
    }
    Source out;
    out.inputs.push_back(s.model);
    std::map<std::string, std::shared_ptr<const Image>> textures;
    for (const std::string& t : voxelize_texture_paths(mesh)) {
        auto img = fa::load_image(t, limits);
        if (img.ok()) {
            textures[t] = std::make_shared<const Image>(std::move(img.value()));
            out.inputs.push_back(t);
        } else {
            out.warnings.push_back(
                "The texture '" + t + "' was not loaded (" + img.error().message +
                "); the cells that use it take the material's base colour. " +
                (img.error().hint.empty() ? "Put the texture in the project next to the model." : img.error().hint));
        }
    }
    for (std::size_t e = 0; e < gltf->embedded.size(); ++e) {
        const GltfEmbeddedImage& emb = gltf->embedded[e];
        if (!emb.is(MeshMap::BaseColor)) continue;  // the voxels take their colours from the base colour
        auto img = decode_image(emb.bytes.data(), emb.bytes.size(), limits);
        if (!img.ok()) {
            // Only a picture some submesh would have used is worth a warning (voxel.from_model's rule): a material no submesh
            // draws with, or one that has a texture file of its own, loses nothing.
            bool used = false;
            for (std::size_t m = 0; m < mesh.submeshes.size() && m < gltf->submeshMaterial.size(); ++m)
                if (gltf->submeshMaterial[m] == emb.material && mesh.submeshes[m].material.texture.empty()) used = true;
            if (!used) continue;
            out.warnings.push_back("The texture embedded in the model (image " + std::to_string(e) +
                                   ") was not decoded (" + img.error().message +
                                   "); the cells that use it take the material's base colour.");
            continue;
        }
        const std::string key = "embedded:" + std::to_string(e);
        textures[key] = std::make_shared<const Image>(std::move(img.value()));
        for (std::size_t m = 0; m < mesh.submeshes.size() && m < gltf->submeshMaterial.size(); ++m)
            if (gltf->submeshMaterial[m] == emb.material && mesh.submeshes[m].material.texture.empty())
                mesh.submeshes[m].material.texture = key;
    }
    auto input = voxelize_input_from_mesh(mesh, textures);
    if (!input.ok()) bad("/model", input.error().message, input.error().hint);
    float lo = 0, hi = 0;
    bool first = true;
    for (const VoxelizeTriangle& t : input->triangles)
        for (const Vec3& p : t.p) {
            lo = first ? p.y : std::min(lo, p.y);
            hi = first ? p.y : std::max(hi, p.y);
            first = false;
        }
    if (first || !(hi - lo > 0))
        bad("/model", "the model has no height: all its triangles lie in one horizontal plane (or it has none).",
            "Stand the model up along +Y (glTF's up axis), or bake a voxel document.");
    const int slices = s.slices != 0 ? s.slices : kDefaultModelSlices;
    VoxelizeOptions opt;
    opt.voxelSize = (hi - lo) / float(slices);  // the model's height is `slices` cells
    auto res = voxelize(*input, opt);
    if (!res.ok()) bad("/model", res.error().message, res.error().hint);
    if (res->grid.sy > kMaxSlices)
        bad("/slices",
            std::format("the model voxelized to {} slices, more than the {} a SpriteStack holds.", res->grid.sy,
                        kMaxSlices),
            "Use `slices` 256 or less.");
    out.grid = std::move(res->grid);
    out.palette = res->palette;
    out.voxelSize = double(res->voxelSize);
    return out;
}

// ---- the prefab --------------------------------------------------------------------------------------------------------------

std::string title_of(const std::string& sheetPath) {  // "assets/sprites/stone_tower.stack.png" -> "Stone Tower"
    std::string name = fs::stem(fs::stem(sheetPath));
    if (name.empty()) name = fs::stem(sheetPath);
    bool up = true;
    for (char& c : name) {
        if (c == '_' || c == '-') c = ' ';
        if (up && c >= 'a' && c <= 'z') c = char(c - 'a' + 'A');
        up = c == ' ';
    }
    return name;
}

Json build_prefab(const Spec& s, const VoxelGrid& g, int columns, std::vector<std::string>& warnings) {
    const double ppu = s.pixelsPerUnit;
    const int cs = s.cellSize;
    const double cw = double(g.sx * cs), ch = double(g.sz * cs);
    Json stack = Json::object({{"texture", s.out}});
    if (s.normals) stack["normalMap"] = s.normalOut;
    stack["slices"] = g.sy;
    stack["columns"] = columns;
    stack["spacing"] = round6(double(cs) / ppu);  // one voxel of height is one voxel of footprint
    stack["size"] = Json::array({round6(cw / ppu), round6(ch / ppu)});
    stack["pivot"] = Json::array({0.5, 0.0});
    stack["pixelArt"] = true;
    stack["lit"] = s.normals;
    Json components = Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})}});
    components["SpriteStack"] = stack;

    if (s.collider != "none") {
        // The footprint of the base slice (slice 0) in voxels; with nothing in it, of every slice.
        auto footprint = [&](int kFrom, int kTo, int& x0, int& x1, int& z0, int& z1, int& filled) {
            x0 = g.sx;
            z0 = g.sz;
            x1 = z1 = -1;
            filled = 0;
            for (int k = kFrom; k < kTo; ++k)
                for (int z = 0; z < g.sz; ++z)
                    for (int x = 0; x < g.sx; ++x)
                        if (g.get(x, k, z) != 0) {
                            x0 = std::min(x0, x);
                            x1 = std::max(x1, x);
                            z0 = std::min(z0, z);
                            z1 = std::max(z1, z);
                            ++filled;
                        }
        };
        int x0, x1, z0, z1, filled;
        footprint(0, 1, x0, x1, z0, z1, filled);
        if (filled == 0) {
            footprint(0, g.sy, x0, x1, z0, z1, filled);
            warnings.push_back(
                "The base slice (slice 0) is empty, so the collider takes the footprint of the whole stack.");
        }
        if (filled > 0) {
            const double bw = double(x1 - x0 + 1), bh = double(z1 - z0 + 1);
            std::string shape = s.collider;
            if (shape == "auto") {
                const double aspect = bw / bh, fill = double(filled) / (bw * bh);
                shape = aspect >= 0.75 && aspect <= 1.0 / 0.75 && fill <= 0.9 ? "circle" : "box";
            }
            // Pixels from the top-left of the cell -> world units from the entity (bottom centre of the cell), +y up.
            const double cx = double(x0 + x1 + 1) / 2.0 * cs, cy = double(z0 + z1 + 1) / 2.0 * cs;
            Json collider = Json::object({{"shape", shape}});
            if (shape == "circle")
                collider["radius"] = round6(std::min(bw, bh) * cs / ppu / 2.0);
            else
                collider["size"] = Json::array({round6(bw * cs / ppu), round6(bh * cs / ppu)});
            collider["offset"] = Json::array({round6((cx - cw / 2.0) / ppu), round6((ch - cy) / ppu)});
            components["Collider2D"] = collider;
        }
    }
    Json entity = Json::object({{"name", title_of(s.out)}});
    entity["components"] = components;
    return Json::object({{"format", "factoria.prefab/1"}, {"entity", entity}});
}

// ---- the command -------------------------------------------------------------------------------------------------------------

void write_png(const std::string& projectDir, const std::string& rel, const Image& img, bool opaque,
               const Json& provenance) {
    std::vector<std::uint8_t> png = opaque ? encode_png_rgb(img) : encode_png(img);
    std::string err;
    if (!write_png_with_recipe(project_write_file(projectDir, rel), std::move(png), provenance.value("recipe", Json()),
                               &err))
        fail("failed", err);
    auto r = assets::update_entry(rel, [&](Json& e) {
        e.erase("analysis");
        e.erase("sheet");
        e["provenance"] = provenance;
    });
    if (!r.ok())
        fail("failed", "'" + rel + "' was written, but assets.json was not updated: " + r.error().message,
             r.error().hint);
    embed_recorded_source(projectDir, rel);
}

Json bake_stack(const std::string& projectDir, const Json& a) {
    const Spec s = parse_spec(a);
    // The places it writes are judged before the work: managed folders and links out are refused, and so is a file that exists.
    std::vector<std::string> targets = {s.out};
    if (s.normals) targets.push_back(s.normalOut);
    if (s.prefab) targets.push_back(s.prefabOut);
    for (const std::string& f : targets) {
        const stdfs::path file = project_write_file(projectDir, f);
        std::error_code ec;
        if (!s.overwrite && stdfs::exists(file, ec))
            fail("exists", "'" + f + "' already exists.",
                 s.prefab && f == s.prefabOut ? "Pass overwrite: true to replace it (the whole prefab, including what "
                                                "was changed in it by hand), or "
                                                "choose another `out`."
                                              : "Pass overwrite: true to replace it, or choose another `out`.");
    }
    require_usable_manifest(projectDir);

    ProjectRootGuard root(projectDir);
    Source src = s.voxel.empty() ? read_model(s, projectDir) : read_voxel(s);
    const VoxelGrid& g = src.grid;
    if (g.filled() == 0)
        fail("empty",
             "There is nothing to draw: the " +
                 std::string(s.voxel.empty() ? "model voxelized to" : "document's frame has") + " no filled voxel.",
             s.voxel.empty() ? "Check that the model has triangles and a height, or raise `slices`."
                             : "Add voxels with voxel.box or voxel.set, or choose another `frame`.");
    const int slices = g.sy;
    const int cw = g.sx * s.cellSize, ch = g.sz * s.cellSize;
    int columns = s.columns;
    if (columns == 0) columns = std::clamp(kDefaultMaxRowPixels / std::max(1, cw), 1, slices);
    if (columns > slices) {
        src.warnings.push_back(
            std::format("`columns` {} is more than the {} slices; the sheet has {} columns.", columns, slices, slices));
        columns = slices;
    }
    const int rows = (slices + columns - 1) / columns;
    const std::int64_t width = std::int64_t(columns) * cw, height = std::int64_t(rows) * ch;
    if (width > kMaxSheetSide || height > kMaxSheetSide || width * height > kMaxSheetPixels)
        bad("/cellSize",
            std::format(
                "the sheet would be {}x{} pixels ({} cells of {}x{}); the most is {} on a side and {} million pixels.",
                width, height, slices, cw, ch, kMaxSheetSide, kMaxSheetPixels >> 20),
            "Lower `cellSize`, use fewer `slices`, or set `columns` so the cells make a squarer sheet.");

    Json result = Json::object({{"sheet", Json::object({{"path", s.out},
                                                        {"width", width},
                                                        {"height", height},
                                                        {"cell", Json::object({{"w", cw}, {"h", ch}})},
                                                        {"slices", slices},
                                                        {"columns", columns},
                                                        {"rows", rows}})},
                                {"size", Json::array({g.sx, g.sy, g.sz})},
                                {"voxelSize", round6(src.voxelSize)},
                                {"written", !s.dryRun},
                                {"dryRun", s.dryRun}});
    if (s.normals) result["normalMap"] = s.normalOut;
    std::vector<std::string> warnings = src.warnings;
    warnings.insert(warnings.end(), s.notes.begin(), s.notes.end());
    Json prefabDoc;
    if (s.prefab) {
        prefabDoc = build_prefab(s, g, columns, warnings);
        result["prefab"] = s.prefabOut;
    }
    if (!s.dryRun) {
        const Sheets sheets = build_sheets(g, src.palette, columns, s.cellSize, s.normals);
        const bool ai = a.contains("ai") ? bool_arg(a, "ai") : [&] {
            const Json e = assets::entry(s.voxel.empty() ? s.model : s.voxel);
            return e.is_object() && e.contains("provenance") && e["provenance"].is_object() &&
                   e["provenance"].value("ai", false);
        }();
        const std::string author = tooling_detail::arg_string(a, "author", false, ai ? "" : "factoria");
        const std::string license = tooling_detail::arg_string(a, "license", false, "CC0-1.0");
        const std::string source = s.voxel.empty() ? s.model : s.voxel;
        Json prefabRecipe;
        if (s.prefab) prefabRecipe = Json::object({{"collider", s.collider}, {"out", s.prefabOut}});
        std::vector<std::string> inputs;
        for (const std::string& in : src.inputs) inputs.push_back(recipe_path(in));
        const Json recipe = make_recipe(projectDir, kCommand,
                                        recipe_args(a, {{"voxel", s.voxel.empty() ? Json() : Json(s.voxel)},
                                                        {"model", s.model.empty() ? Json() : Json(s.model)},
                                                        {"out", s.out},
                                                        {"dryRun", Json()},
                                                        {"prefab", s.prefab ? prefabRecipe : Json()}}),
                                        inputs);
        auto provenance_for = [&](const std::string& extra) {
            Json p = Json::object(
                {{"origin", "generated"},
                 {"ai", ai},
                 {"kind", "image"},
                 {"provider", "factoria assets.bake_stack"},
                 {"license", license},
                 {"notes", std::format("SpriteStack sheet baked from '{}': {} slices of {}x{} px, {} column(s).{}",
                                       source, slices, cw, ch, columns, extra)},
                 {"date", assets::today()},
                 {"source", source}});
            if (!author.empty()) p["author"] = author;
            p["recipe"] = recipe;
            return p;
        };
        write_png(projectDir, s.out, sheets.color, false, provenance_for(""));
        if (s.normals)
            write_png(projectDir, s.normalOut, sheets.normal, true,
                      provenance_for(" This is its tangent-space normal sheet (+Y up the picture)."));
        if (s.prefab) {
            std::string perr;
            if (!tooling_detail::write_file(project_write_file(projectDir, s.prefabOut), dump_scene_json(prefabDoc),
                                            &perr))
                fail("failed",
                     "The sheet was baked and recorded, but the prefab '" + s.prefabOut +
                         "' could not be written: " + perr,
                     "Check that the folder is writable and the file is not open in another program, then call again "
                     "with "
                     "overwrite: true.");
        }
        result["$image"] =
            Json::object({{"path", fs::path_to_utf8(project_file(projectDir, s.out))}, {"mimeType", "image/png"}});
    }
    result["warnings"] = warnings;
    Json next = Json::array();
    next.push_back(std::format(
        "Draw it with a SpriteStack: texture \"{}\", slices {}, columns {}{}. The view is from above: voxel x runs "
        "right and voxel z DOWN the picture, so the side of the model facing +Z is the bottom of each cell. "
        "Slice 0 is the bottom one.",
        s.out, slices, columns,
        s.normals ? std::format(", normalMap \"{}\" and lit true (with a Light2D)", s.normalOut) : std::string()));
    if (s.prefab)
        next.push_back("The prefab '" + s.prefabOut +
                       "' has the SpriteStack (one voxel = one pixel of the sheet at pixelsPerUnit) and a Collider2D "
                       "from the base slice's "
                       "footprint. Place it with scene.spawn {\"prefab\": ...} or a scene entry {\"prefab\": ...}.");
    next.push_back("Make it again after changing the source with assets.regenerate (the recipe is in the provenance of "
                   "assets.json).");
    result["nextSteps"] = next;
    return result;
}

}  // namespace

std::vector<std::pair<std::string, std::string>> stack_files_written(const Json& args) {
    const Spec s = parse_spec(args);
    std::vector<std::pair<std::string, std::string>> out{{"/out", s.out}};
    if (s.normals) out.push_back({"/normals", s.normalOut});
    if (s.prefab) out.push_back({"/prefab", s.prefabOut});
    return out;
}

void register_bake_stack_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Turn a voxel document or a 3D model into the slice sheet of a SpriteStack (a pseudo-3D top-down "
                   "sprite), with an "
                   "optional normal sheet and prefab.";
    info.description =
        "Writes the PNG sheet a SpriteStack draws: slice k is the layer y = k of the voxel document (slice 0 = the "
        "bottom one) and is "
        "cell k of the sheet, `columns` cells per row, left to right and then top to bottom. No GPU is needed. A "
        "`model` (.glb, .gltf) "
        "is voxelized first, `slices` cells high. `normals` also writes the normal sheet, `prefab` a prefab with the "
        "SpriteStack and "
        "a Collider2D, and the recipe goes to assets.json so assets.regenerate repeats it. Example: "
        "{\"voxel\":\"assets/voxels/"
        "crate.voxel.json\",\"normals\":true,\"prefab\":true,\"pixelsPerUnit\":16}" FA_COMMAND_DETAILS
        "The view is from ABOVE: voxel x runs to the right of the picture and voxel z DOWN it (+Z is the bottom row of "
        "a cell); a pixel "
        "is the palette colour of the voxel, an empty one is transparent, and `cellSize` pixels make one voxel "
        "(nearest neighbour). A `columns` larger than the slice count is clipped to it, with a warning. "
        "The normal sheet is <out without .png>_n.png, the same layout in tangent space like Sprite.normalMap (R, G, B "
        "= x, y, z of "
        "the unit normal as round((v * 0.5 + 0.5) * 255), +x right, +y UP the picture, +z toward the viewer): a filled "
        "voxel's normal "
        "is the sum of its exposed faces (the top face is +z; a side face whose neighbour in the slice is empty points "
        "away from the "
        "voxel), a voxel with none exposed or an empty one is flat (128, 128, 255). The prefab is <out without "
        ".png>.prefab.json: "
        "spacing and size set so one voxel is cellSize pixels of the sheet at `pixelsPerUnit`, lit when there are "
        "normals, and a "
        "Collider2D from the footprint of the base slice (auto: a circle for a round footprint, a box otherwise). "
        "Result: {sheet: {path, width, height, cell: {w, h}, slices, columns, rows}, size: [x, y, z] voxels, "
        "voxelSize, normalMap?, "
        "prefab?, written, dryRun, warnings, nextSteps}. `dryRun` measures and reports and writes nothing. A voxel "
        "document gives one "
        "slice per voxel of height (at most 256); `slices` must then be left out or equal to it. Details: docs "
        "ASSETS_BAKE_STACK.md.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"voxel",
                Json::object({{"type", "string"},
                              {"description",
                               "The voxel document to bake (.voxel.json). Exactly one of `voxel` and `model`."}})},
               {"model", Json::object({{"type", "string"},
                                       {"description",
                                        "A glTF model (.glb, .gltf) to voxelize and bake. Exactly one of `voxel` and "
                                        "`model`."}})},
               {"slices",
                Json::object({{"type", "integer"},
                              {"minimum", 1},
                              {"maximum", 256},
                              {"description",
                               "A model: how many cells high it is voxelized (default 16). A voxel document: leave "
                               "out (one slice per voxel of height) or give its height."}})},
               {"columns",
                Json::object({{"type", "integer"},
                              {"minimum", 1},
                              {"maximum", 256},
                              {"description",
                               "Cells per row of the sheet. Default: as many as fit a row of 4096 pixels (at most "
                               "all the slices)."}})},
               {"cellSize",
                Json::object(
                    {{"type", "integer"},
                     {"minimum", 1},
                     {"maximum", 16},
                     {"default", 1},
                     {"description", "Pixels per voxel side: the cell is sizeX x sizeZ voxels times this, scaled with "
                                     "nearest neighbour."}})},
               {"frame",
                Json::object({{"type", "integer"},
                              {"minimum", 0},
                              {"default", 0},
                              {"description",
                               "The animation frame of the voxel document to bake (its visible layers flattened)."}})},
               {"normals",
                Json::object(
                    {{"type", "boolean"},
                     {"default", false},
                     {"description", "Also write the normal sheet <out without .png>_n.png for a lit SpriteStack."}})},
               {"out", Json::object(
                           {{"type", "string"},
                            {"x-fa-path", "write"},
                            {"description", "The PNG sheet under assets/. Default assets/sprites/<name>.stack.png."}})},
               {"prefab",
                Json::object(
                    {{"description",
                      "true or {collider, out}: also write a prefab (<out without .png>.prefab.json) with the "
                      "SpriteStack and a Collider2D from the base slice's footprint."},
                     {"oneOf",
                      Json::array({Json::object({{"type", "boolean"}}),
                                   Json::object(
                                       {{"type", "object"},
                                        {"additionalProperties", false},
                                        {"properties",
                                         Json::object(
                                             {{"collider",
                                               Json::object({{"type", "string"},
                                                             {"description", "auto (default), box, circle or none."}})},
                                              {"out", Json::object({{"type", "string"},
                                                                    {"x-fa-path", "write"},
                                                                    {"description", "Where to write the prefab, ending "
                                                                                    "in .prefab.json."}})}})}})})}})},
               {"pixelsPerUnit",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0.01},
                     {"maximum", 10000},
                     {"default", 1},
                     {"description", "Prefab only: pixels of the sheet per world unit. The slice size and the "
                                     "spacing are set from it (1 = one texel per unit, as a SpriteStack with no "
                                     "`size`)."}})},
               {"dryRun",
                Json::object(
                    {{"type", "boolean"}, {"default", false}, {"description", "Measure and report; write nothing."}})},
               {"overwrite",
                Json::object({{"type", "boolean"},
                              {"default", false},
                              {"description", "Replace the sheet, normal sheet and prefab when they exist."}})},
               {"ai",
                Json::object({{"type", "boolean"},
                              {"description",
                               "Override the AI disclosure. Default: true when the source is recorded as AI-made."}})},
               {"author",
                Json::object({{"type", "string"}, {"description", "Who gets the credit in the provenance record."}})},
               {"license", Json::object({{"type", "string"},
                                         {"default", "CC0-1.0"},
                                         {"description", "License of the sheet for the provenance record."}})}})}});
    mark_paths(info.inputSchema, "read", {"voxel", "model"});
    registry.add(info, [projectDir](const Json& args) { return bake_stack(projectDir, args); });
    declare_command_capabilities(registry, {{kCommand, capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
