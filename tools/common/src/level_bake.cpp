// level.bake: a level document (`*.level.json`) into one .glb per column with a lightmap unwrap (TEXCOORD_1), a manifest and the records
// in assets.json. The file layout and the rules of freshness are in fa/scene/level_bake.h and fa/tooling/level_bake.h.
#include "fa/tooling/level_bake.h"

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <optional>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/scene/lightmap_uv.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;
using assets_detail::ProjectRootGuard;

constexpr const char* kCommand = "level.bake";
constexpr const char* kExample = "assets/levels/town.level.json";
constexpr const char* kProvider = "factoria level.bake";

std::string normalized(const std::string& rel) {
    auto norm = fs::normalize_checked(rel);
    return norm.ok() && !norm->empty() ? *norm : rel;
}

double round4(double v) { return std::round(v * 10000.0) / 10000.0; }

std::string strip_slashes(std::string s) {
    while (!s.empty() && s.back() == '/') s.pop_back();
    return s;
}

std::string folder_for(const std::string& rel, const std::string& out) {
    return out.empty() ? level_bake_default_folder(rel) : strip_slashes(normalized(out));
}

// ---- the options as JSON (the command's arguments) ----

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    assets_detail::arg_error(kCommand, pointer, what, hint);
}

std::optional<bool> bool_option(const Json& a, const char* key) {
    if (!a.contains(key) || a[key].is_null()) return std::nullopt;
    if (!a[key].is_boolean()) bad(std::string("/") + key, "expected true or false.", "Write true or false.");
    return a[key].get<bool>();
}

LevelBakeOptions options_of(const Json& a) {
    assets_detail::check_arg_keys(kCommand, a, "", {"path", "out", "dryRun", "overwrite"});
    LevelBakeOptions o;
    if (a.contains("out") && !a["out"].is_null()) {
        if (!a["out"].is_string() || a["out"].get<std::string>().empty())
            bad("/out", "expected a project folder under assets/.", "Example: \"assets/levels/town\".");
        o.out = a["out"].get<std::string>();
    }
    o.overwrite = bool_option(a, "overwrite").value_or(false);
    o.dryRun = bool_option(a, "dryRun").value_or(false);
    return o;
}

// ---- files ----

bool is_regular(const stdfs::path& p) {
    std::error_code ec;
    return stdfs::is_regular_file(p, ec);
}

// A lightmap unwrap of the column and the .glb bytes of it.
struct Column {
    LevelBakeCell cell;
    std::vector<std::uint8_t> bytes;  // empty: the column has nothing to draw
};

Result<Column> build_column(const LevelDoc& doc, const LevelCell& listed, const std::string& folder,
                            const std::string& hash) {
    const LevelCellCoord at = listed.coord;
    Column out;
    out.cell.x = at.x;
    out.cell.z = at.z;
    out.cell.inputHash = hash;
    auto built = level_build_cell(doc, listed);
    if (!built.ok())
        return make_error(
            std::format("level.bake: column ({}, {}) cannot be built: {}", at.x, at.z, built.error().message),
            built.error().hint);
    if (built->empty()) return out;  // every brush in it is cut away
    const MeshInput& in = built->render;
    if (built->triangles > kLightmapUvMaxTriangles)
        return make_error(
            std::format("level.bake: column ({}, {}) has {} triangles, more than the {} one lightmap unwrap takes.",
                        at.x, at.z, built->triangles, kLightmapUvMaxTriangles),
            std::format("Set a smaller `cellSize` in the level document (now {}, try {}) so every column has fewer "
                        "triangles, or simplify the brushes there.",
                        doc.cellSize, std::max(1.0f, std::floor(doc.cellSize / 2))));
    std::vector<Vec3> positions(in.positions.size() / 3), normals(in.normals.size() / 3);
    for (std::size_t i = 0; i < positions.size(); ++i)
        positions[i] = {in.positions[i * 3], in.positions[i * 3 + 1], in.positions[i * 3 + 2]};
    for (std::size_t i = 0; i < normals.size(); ++i)
        normals[i] = {in.normals[i * 3], in.normals[i * 3 + 1], in.normals[i * 3 + 2]};
    auto uv = generate_lightmap_uv(positions, normals, in.indices);
    if (!uv.ok())
        return make_error(std::format("level.bake: the lightmap unwrap of column ({}, {}) failed: {}", at.x, at.z,
                                      uv.error().message),
                          uv.error().hint.empty() ? "Use a smaller `cellSize` or simplify the brushes of that column."
                                                  : uv.error().hint);
    MeshInput outIn;
    const std::size_t n = uv->source.size();
    outIn.positions.reserve(n * 3);
    outIn.normals.reserve(n * 3);
    outIn.uvs.reserve(n * 2);
    outIn.uvs1.reserve(n * 2);
    for (std::size_t i = 0; i < n; ++i) {
        const std::size_t s = uv->source[i];
        for (int k = 0; k < 3; ++k) outIn.positions.push_back(in.positions[s * 3 + std::size_t(k)]);
        if (!in.normals.empty())
            for (int k = 0; k < 3; ++k) outIn.normals.push_back(in.normals[s * 3 + std::size_t(k)]);
        if (!in.uvs.empty())
            for (int k = 0; k < 2; ++k) outIn.uvs.push_back(in.uvs[s * 2 + std::size_t(k)]);
        outIn.uvs1.push_back(uv->uv[i].x);
        outIn.uvs1.push_back(uv->uv[i].y);
    }
    outIn.indices = uv->indices;  // the same triangles in the same order: the submeshes' ranges stay valid
    outIn.hasIndices = true;
    outIn.submeshes = in.submeshes;
    auto data = build_mesh_data(outIn);
    if (!data.ok())
        return make_error(std::format("level.bake: column ({}, {}): {}", at.x, at.z, data.error().message),
                          data.error().hint);
    out.cell.file = level_bake_cell_file(at);
    auto glb = mesh_to_glb(*data, level_bake_file_path(folder, out.cell.file));
    if (!glb.ok())
        return make_error(std::format("level.bake: column ({}, {}): {}", at.x, at.z, glb.error().message),
                          glb.error().hint);
    out.bytes = std::move(*glb);
    out.cell.bytes = out.bytes.size();
    out.cell.sha256 = sha256_hex(out.bytes.data(), out.bytes.size());
    out.cell.bmin = data->bmin;
    out.cell.bmax = data->bmax;
    out.cell.vertices = data->vertex_count();
    out.cell.triangles = data->triangle_count();
    return out;
}

std::vector<std::string> slots_with_material_file(const LevelDoc& doc) {
    std::vector<std::string> out;
    for (const LevelMaterial& m : doc.materials)
        if (!m.material.empty()) out.push_back(m.name);
    return out;
}

std::string write_hint() {
    return "Check that the folder is writable. On Windows a file that is open elsewhere (the editor or a running game "
           "draws it) "
           "cannot be replaced: close it and run level.bake again. The old manifest still stands; the columns written "
           "before the failure "
           "are already the new ones, so the next level.bake sees them as changed and does the rest.";
}

}  // namespace

const char* level_bake_state_name(LevelBakeState state) {
    switch (state) {
        case LevelBakeState::Fresh: return "fresh";
        case LevelBakeState::Missing: return "missing";
        case LevelBakeState::Stale: return "stale";
        case LevelBakeState::Broken: return "broken";
    }
    return "missing";
}

LevelBakeStatus level_bake_status(const std::string& projectDir, const std::string& docPath,
                                  const std::string& folder) {
    LevelBakeStatus status;
    ProjectRootGuard root(projectDir);
    const std::string rel = normalized(docPath);
    status.folder = folder_for(rel, folder);
    status.manifest = level_bake_manifest_path(status.folder, rel);
    status.hint = "Bake it with: factoria call level.bake '" + Json::object({{"path", rel}}).dump() + "'.";
    auto doc = load_level_doc(rel);
    if (!doc.ok()) {
        status.state = LevelBakeState::Broken;
        status.reason = doc.error().message;
        status.hint = doc.error().hint;
        return status;
    }
    auto cells = level_cells_of(*doc);
    if (!cells.ok()) {
        status.state = LevelBakeState::Broken;
        status.reason = cells.error().message;
        status.hint = cells.error().hint;
        return status;
    }
    std::optional<LevelBakeManifest> manifest;
    status.recorded = fs::exists(status.manifest);
    if (status.recorded) {
        auto m = load_level_bake_manifest(status.manifest);
        if (!m.ok()) {
            status.state = LevelBakeState::Stale;
            status.reason = m.error().message;
            return status;
        }
        manifest = std::move(*m);
    }
    const LevelBakeCheck check = level_bake_check(*doc, *cells, manifest ? &*manifest : nullptr, status.folder, true);
    status.fresh = check.count(LevelBakeCellState::Fresh);
    status.stale = check.count(LevelBakeCellState::Stale);
    status.missing = check.count(LevelBakeCellState::Missing);
    status.removed = check.count(LevelBakeCellState::Removed);
    status.reason = check.reason;
    if (check.fresh)
        status.state = LevelBakeState::Fresh;
    else if (!manifest || (status.stale == 0 && status.removed == 0))
        status.state = LevelBakeState::Missing;
    else
        status.state = LevelBakeState::Stale;
    if (!check.fresh && manifest && manifest->document != rel) {
        status.state = LevelBakeState::Stale;
        status.reason = "the manifest was made from '" + manifest->document + "', not from this document";
    }
    return status;
}

Result<LevelBakeResult> bake_level_document(const std::string& projectDir, const std::string& relIn,
                                            const LevelBakeOptions& options) {
    ProjectRootGuard root(projectDir);
    const std::string rel = normalized(relIn);
    auto loaded = load_level_doc(rel);
    if (!loaded.ok()) return make_error(loaded.error().message, loaded.error().hint);
    const LevelDoc& doc = *loaded;
    auto listed = level_cells_of(doc);
    if (!listed.ok()) return make_error(listed.error().message, listed.error().hint);

    const std::string folder = folder_for(rel, options.out);
    if (!starts_with(folder, "assets/"))
        return make_error("level.bake /out: '" + folder + "' is not under assets/.",
                          "Bake into a folder of assets/, e.g. \"" + level_bake_default_folder(rel) +
                              "\" (the default); LevelGeometry.baked names it.");
    LevelBakeResult result;
    result.document = rel;
    result.folder = folder;
    result.manifest = level_bake_manifest_path(folder, rel);
    result.dryRun = options.dryRun;

    // the old bake, if it is this document's
    std::optional<LevelBakeManifest> old;
    if (fs::exists(result.manifest)) {
        auto m = load_level_bake_manifest(result.manifest);
        if (m.ok() && m->document == rel) {
            old = std::move(*m);
        } else if (!options.overwrite) {
            return make_error("level.bake: '" + result.manifest + "' " +
                                  (m.ok() ? "was made from '" + m->document + "', not from '" + rel + "'."
                                          : "cannot be read: " + m.error().message),
                              "Pass overwrite: true to replace it, or choose another folder with `out`.");
        }
    }
    const LevelBakeCheck check = level_bake_check(doc, *listed, old ? &*old : nullptr, folder, true);

    // ---- build the columns that are stale or missing
    LevelBakeManifest manifest;
    manifest.document = rel;
    manifest.cellSize = doc.cellSize;
    manifest.bakeVersion = kLevelBakeVersion;
    manifest.lightmapUvVersion = kLightmapUvVersion;
    manifest.docHash = level_bake_doc_hash(doc);
    manifest.slotsWithMaterialFile = slots_with_material_file(doc);
    std::vector<Column> toWrite;
    for (std::size_t i = 0; i < listed->size(); ++i) {
        const LevelCell& cell = (*listed)[i];
        LevelBakeCellResult cr;
        cr.x = cell.coord.x;
        cr.z = cell.coord.z;
        if (check.cells[i].state == LevelBakeCellState::Fresh) {
            const LevelBakeCell* kept = old->find(cell.coord.x, cell.coord.z);
            manifest.cells.push_back(*kept);
            cr.state = kept->file.empty() ? "empty" : "unchanged";
            cr.file = kept->file.empty() ? "" : level_bake_file_path(folder, kept->file);
            cr.vertices = kept->vertices;
            cr.triangles = kept->triangles;
            cr.bytes = kept->bytes;
            cr.bmin = kept->bmin;
            cr.bmax = kept->bmax;
            result.cells.push_back(cr);
            continue;
        }
        auto col = build_column(doc, cell, folder, level_bake_cell_hash(doc, cell));
        if (!col.ok()) return make_error(col.error().message, col.error().hint);
        ++result.cellsBuilt;
        cr.state = col->bytes.empty() ? "empty" : "written";
        cr.file = col->cell.file.empty() ? "" : level_bake_file_path(folder, col->cell.file);
        cr.vertices = std::size_t(col->cell.vertices);
        cr.triangles = std::size_t(col->cell.triangles);
        cr.bytes = std::size_t(col->cell.bytes);
        cr.bmin = col->cell.bmin;
        cr.bmax = col->cell.bmax;
        result.cells.push_back(cr);
        manifest.cells.push_back(col->cell);
        if (!col->bytes.empty()) toWrite.push_back(std::move(*col));
    }
    for (const LevelBakeCell& c : manifest.cells) {
        result.triangles += std::size_t(c.triangles);
        result.bytes += std::size_t(c.bytes);
    }
    result.meshRenderers = Json::array();
    for (const LevelBakeCell& c : manifest.cells)
        if (!c.file.empty())
            result.meshRenderers.push_back(
                Json::object({{"x", c.x}, {"z", c.z}, {"mesh", level_bake_file_path(folder, c.file)}}));
    for (const std::string& slot : manifest.slotsWithMaterialFile)
        result.warnings.push_back(
            "Slot '" + slot +
            "' names a material file, which the baked columns do not use: a MeshRenderer draws a mesh with one "
            "material, so every slot draws with its own colour and texture in the baked files.");
    std::vector<std::string> removed;  // files of the columns the old manifest had and the document no longer has
    if (old)
        for (const LevelBakeCell& o : old->cells) {
            const bool kept = std::any_of(manifest.cells.begin(), manifest.cells.end(), [&](const LevelBakeCell& c) {
                return c.x == o.x && c.z == o.z && c.file == o.file;
            });
            if (!kept && !o.file.empty()) removed.push_back(level_bake_file_path(folder, o.file));
        }
    result.removed = removed;
    if (options.dryRun) return result;

    // ---- the files and their records
    try {
        assets_detail::require_usable_manifest(projectDir);
        // a file at a column's place that no bake of this level made is not replaced without `overwrite`
        std::vector<stdfs::path> paths;
        for (const Column& c : toWrite) {
            const std::string fileRel = level_bake_file_path(folder, c.cell.file);
            auto path = assets_detail::project_write_path(projectDir, fileRel);
            if (!path.ok()) return make_error(path.error().message, path.error().hint);
            paths.push_back(*path);
            if (!options.overwrite && is_regular(*path) && !(old && old->find(c.cell.x, c.cell.z))) {
                auto existing = tooling_detail::read_file(*path);
                const std::string_view view(reinterpret_cast<const char*>(c.bytes.data()), c.bytes.size());
                if (!existing || *existing != view)
                    return make_error("'" + fileRel + "' already exists and no bake of '" + rel + "' made it.",
                                      "Pass overwrite: true to replace it, or choose another folder with `out`.");
            }
        }
        auto manifestPath = assets_detail::project_write_path(projectDir, result.manifest);
        if (!manifestPath.ok()) return make_error(manifestPath.error().message, manifestPath.error().hint);

        std::string err;
        for (std::size_t i = 0; i < toWrite.size(); ++i) {
            const std::string_view view(reinterpret_cast<const char*>(toWrite[i].bytes.data()),
                                        toWrite[i].bytes.size());
            auto existing = tooling_detail::read_file(paths[i]);
            if (existing && *existing == view) continue;  // the same bytes: the file is left as it is
            if (!tooling_detail::write_file(paths[i], view, &err))
                return make_error("Cannot write '" + level_bake_file_path(folder, toWrite[i].cell.file) + "': " + err,
                                  write_hint());
            ++result.cellsWritten;
        }

        // assets.json: the provenance of every column file, the recipe on the manifest, the entries of removed files gone
        const Json recipeArgs =
            options.out.empty() ? Json::object({{"path", rel}}) : Json::object({{"path", rel}, {"out", folder}});
        Json recipe = assets_detail::make_recipe(projectDir, kCommand, recipeArgs, {rel});
        auto prov = [&](const std::string& notes) {
            return Json::object({{"origin", "original"},
                                 {"ai", false},
                                 {"provider", kProvider},
                                 {"license", "CC0-1.0"},
                                 {"author", "factoria"},
                                 {"source", rel},
                                 {"notes", notes},
                                 {"date", assets::today()}});
        };
        auto updated = assets::update_manifest([&](Json& d) {
            if (!d.contains("assets") || !d["assets"].is_object()) d["assets"] = Json::object();
            Json& all = d["assets"];
            for (const LevelBakeCell& c : manifest.cells) {
                if (c.file.empty()) continue;
                const std::string key = level_bake_file_path(folder, c.file);
                Json e = all.contains(key) && all[key].is_object() ? all[key] : Json::object();
                const Json previous = e.value("provenance", Json());
                e.erase("analysis");
                Json p = prov(
                    std::format("Column ({}, {}) of the level '{}', {} triangles; TEXCOORD_1 is its lightmap unwrap.",
                                c.x, c.z, rel, c.triangles));
                p["kind"] = "model3d";
                if (previous.is_object() && previous.value("provider", std::string()) == kProvider) {
                    if (previous.value("license", Json()).is_string()) p["license"] = previous["license"];
                    if (previous.value("author", Json()).is_string()) p["author"] = previous["author"];
                }
                e["provenance"] = p;
                all[key] = std::move(e);
            }
            {
                Json e = all.contains(result.manifest) && all[result.manifest].is_object() ? all[result.manifest]
                                                                                           : Json::object();
                Json p = prov("The record of the bake of the level '" + rel +
                              "': the columns, their hashes and the versions.");
                p["recipe"] = recipe;
                e["provenance"] = p;
                all[result.manifest] = std::move(e);
            }
        });
        if (!updated.ok())
            return make_error("The columns were written, but assets.json was not updated: " + updated.error().message,
                              updated.error().hint);

        // the manifest LAST: until it is there the old one describes the old files
        const std::string text = level_bake_manifest_to_json(manifest).dump(2) + "\n";
        auto existing = tooling_detail::read_file(*manifestPath);
        if ((!existing || *existing != text) && !tooling_detail::write_file(*manifestPath, text, &err))
            return make_error("Cannot write '" + result.manifest + "': " + err, write_hint());
        result.written = true;

        // the files of columns the document lost (only the ones the old manifest lists)
        // A file that cannot be deleted (open elsewhere on Windows) stays on disk, so it stays in `removed` no longer and in
        // assets.json still: the entry is dropped only for a file that is gone.
        std::vector<std::string> gone;
        for (const std::string& file : removed) {
            auto path = assets_detail::project_write_path(projectDir, file);
            std::error_code ec;
            if (path.ok() && starts_with(file, "assets/") && (fs::remove_file(*path, ec) || !is_regular(*path))) {
                gone.push_back(file);
            } else {
                result.warnings.push_back("'" + file +
                                          "' belongs to a column the level no longer has but could not be deleted" +
                                          (ec ? ": " + ec.message() : std::string()) +
                                          ". It stays in assets.json and the new manifest no longer lists it, so "
                                          "level.bake will not try again: delete it by hand once it is closed.");
            }
        }
        result.removed = gone;
        if (!gone.empty()) {
            auto cleaned = assets::update_manifest([&](Json& d) {
                if (!d.contains("assets") || !d["assets"].is_object()) return;
                for (const std::string& file : gone) d["assets"].erase(file);
            });
            if (!cleaned.ok())
                result.warnings.push_back("The deleted files are still listed in assets.json: " +
                                          cleaned.error().message);
        }
    } catch (const CommandError& e) {
        return make_error(e.what(), e.hint);
    }
    return result;
}

std::vector<std::string> find_level_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        std::error_code e2;
        if (it->is_directory(e2)) {
            if ((!name.empty() && name[0] == '.') || name == "node_modules" || rel == "build")
                it.disable_recursion_pending();
            continue;
        }
        if (ends_with(to_lower(name), kLevelDocSuffix)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

namespace {

std::vector<std::string> find_level_manifests(const std::string& projectDir) {
    std::vector<std::string> out;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        std::error_code e2;
        if (it->is_directory(e2)) {
            if ((!name.empty() && name[0] == '.') || name == "node_modules" || rel == "build")
                it.disable_recursion_pending();
            continue;
        }
        if (ends_with(to_lower(name), kLevelBakeManifestSuffix)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

}  // namespace

Result<std::vector<LevelBakeResult>> bake_level_documents_if_needed(const std::string& projectDir,
                                                                    std::vector<std::string>* warnings) {
    std::vector<LevelBakeResult> baked;
    for (const std::string& manifestRel : find_level_manifests(projectDir)) {
        // Only a level that was baked before is made again (its manifest names it); one that never was is drawn live.
        std::optional<LevelBakeManifest> manifest;
        {
            ProjectRootGuard root(projectDir);
            auto m = load_level_bake_manifest(manifestRel);
            if (!m.ok()) continue;  // project.validate reports a manifest that does not read
            manifest = std::move(*m);
        }
        std::error_code ec;
        if (!is_regular(fs::path_from_utf8(projectDir) / fs::path_from_utf8(manifest->document)))
            continue;  // its document is gone
        const std::string folder = fs::path_to_utf8(fs::path_from_utf8(manifestRel).parent_path());
        if (!starts_with(folder, "assets/")) {
            // level.bake writes only under assets/: a manifest elsewhere (a copy, a leftover) is not a reason to stop the export
            if (warnings)
                warnings->push_back(
                    "export: '" + manifestRel + "' is a level bake record outside assets/, so '" + manifest->document +
                    "' was not baked again for it. Delete the file, or move it with its columns under assets/.");
            continue;
        }
        const LevelBakeStatus status = level_bake_status(projectDir, manifest->document, folder);
        if (status.state != LevelBakeState::Stale && status.state != LevelBakeState::Missing) continue;
        LevelBakeOptions o;
        o.out = folder;
        o.overwrite = true;  // its files carry this level's manifest (checked above)
        auto r = bake_level_document(projectDir, manifest->document, o);
        if (!r.ok())
            return make_error("export: " + manifest->document +
                                  " is baked but could not be baked again: " + r.error().message,
                              r.error().hint);
        baked.push_back(std::move(*r));
    }
    return baked;
}

}  // namespace fa

// ---- the command ----

namespace fa::assets_detail {

namespace {

Json vec_json(Vec3 v) { return Json::array({round4(v.x), round4(v.y), round4(v.z)}); }

Json prop(const char* type, const std::string& what) { return Json::object({{"type", type}, {"description", what}}); }

Json result_json(const LevelBakeResult& r, const char* reasonBefore) {
    Json cells = Json::array();
    for (const LevelBakeCellResult& c : r.cells)
        cells.push_back(
            Json::object({{"x", c.x},
                          {"z", c.z},
                          {"file", c.file},
                          {"state", c.state},
                          {"vertices", c.vertices},
                          {"triangles", c.triangles},
                          {"bytes", c.bytes},
                          {"bounds", Json::object({{"min", vec_json(c.bmin)}, {"max", vec_json(c.bmax)}})}}));
    Json out = Json::object({{"document", r.document},
                             {"folder", r.folder},
                             {"manifest", r.manifest},
                             {"stateBefore", reasonBefore},
                             {"cells", cells},
                             {"cellsBuilt", r.cellsBuilt},
                             {"cellsWritten", r.cellsWritten},
                             {"removed", r.removed},
                             {"triangles", r.triangles},
                             {"bytes", r.bytes},
                             {"written", r.written},
                             {"meshRenderers", r.meshRenderers}});
    if (r.dryRun) out["dryRun"] = true;
    if (!r.warnings.empty()) out["warnings"] = r.warnings;
    return out;
}

Json level_bake_command(const std::string& projectDir, const Json& a) {
    LevelBakeOptions options = options_of(a);
    if (!a.contains("path") || !a["path"].is_string())
        bad("/path", "is required: the level document to bake.",
            std::string("Example: {\"path\":\"") + kExample + "\"}.");
    const std::string rel = normalized(a["path"].get<std::string>());
    if (!ends_with(to_lower(rel), kLevelDocSuffix))
        bad("/path", "'" + rel + "' is not a level document (its name must end in " + kLevelDocSuffix + ").",
            std::string("Example: \"") + kExample + "\".");
    std::error_code ec;
    if (!stdfs::is_regular_file(project_file(projectDir, rel), ec)) {
        const std::vector<std::string> all = find_level_documents(projectDir);
        fail("not_found", "/path: '" + rel + "' does not exist.",
             all.empty() ? "level.create {\"path\":\"" + std::string(kExample) + "\"} makes a level document."
                         : did_you_mean(rel, all) + " Level documents: " + join(all, ", ") + ".");
    }
    const LevelBakeStatus status = level_bake_status(projectDir, rel, options.out);
    if (status.state == LevelBakeState::Broken) fail("invalid_document", status.reason, status.hint);
    auto baked = bake_level_document(projectDir, rel, options);
    if (!baked.ok()) fail("failed", baked.error().message, baked.error().hint);
    Json result = result_json(*baked, level_bake_state_name(status.state));
    Json steps = Json::array();
    if (options.dryRun)
        steps.push_back("Nothing was written. Call level.bake again without dryRun to write " + baked->manifest + ".");
    else
        steps.push_back(
            "Set LevelGeometry.baked to \"" + baked->folder +
            "\": the level then draws these files while the bake is fresh and builds live when it is not (the collider "
            "is always built live). lightmap.bake takes the columns' files like any model.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_level_bake_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "level.bake";
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Bake a level document (*.level.json) into one .glb per column with lightmap UVs, plus a manifest.";
    info.description = "Builds every column of the level (the same mesh LevelGeometry builds live) and writes, in "
                       "assets/levels/<name>/ "
                       "(`out` changes the folder), cell_<x>_<z>.glb for each column that has geometry (TEXCOORD_1 is "
                       "the lightmap unwrap, one "
                       "primitive per material slot) and <name>.levelbake.json, the manifest. Set LevelGeometry.baked "
                       "to the folder to draw the "
                       "files; a stale or missing bake falls back to the live build with one warning, and the collider "
                       "is always the live one. "
                       "Details: docs/modeling/MODELING_LEVELS.md (Baking a level)." FA_COMMAND_DETAILS
                       "The manifest holds the document, the versions, each column's file, size, SHA-256, bounds and "
                       "the hash of the part of the "
                       "document it was made from. Only the columns whose hash changed are built again, and a file "
                       "whose bytes do not change "
                       "is not rewritten; the files of columns the document lost are deleted (only ones the old "
                       "manifest lists); the manifest is "
                       "written last. The same document always gives the same bytes. A column of more than 250000 "
                       "triangles is an error that "
                       "says to use a smaller `cellSize`. Slots that name a *.material.json draw with their colour and "
                       "texture here (a "
                       "MeshRenderer takes one material per entity); the result warns about them. assets.json records "
                       "the provenance of each "
                       "file and the recipe on the manifest, so assets.regenerate and project.validate know when it is "
                       "stale, and `factoria "
                       "export` bakes again the levels that were baked before. Run lightmap.bake on a column file to "
                       "bake light into it. "
                       "Example: {\"path\":\"assets/levels/town.level.json\"}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"additionalProperties", false},
         {"required", Json::array({"path"})},
         {"properties",
          Json::object(
              {{"path", assets_detail::path_property(
                            "write", "The level document to bake (project-relative, ending in .level.json).")},
               {"out", assets_detail::path_property(
                           "write", "The folder to write, under assets/ (default assets/levels/<document name>). "
                                    "LevelGeometry.baked names it.")},
               {"dryRun",
                prop("boolean", "Build the stale columns and report the counts, bounds and files, but write nothing.")},
               {"overwrite",
                prop("boolean", "Replace a column file or a manifest that no bake of this level made.")}})}});
    registry.add(info, [projectDir](const Json& args) {
        return level_bake_command(projectDir, args.is_null() ? Json::object() : args);
    });
}

}  // namespace fa::assets_detail
