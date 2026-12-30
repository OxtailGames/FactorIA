// Displacement step of an export (MeshRenderer.displacementMap, docs/assets/ASSETS_DISPLACEMENT.md): the cluster file of
// every displaced mesh a scene or a prefab names is packed as displacement/<hex>.fclu (fa/scene/mesh_displacement.h), and a
// displacement map nothing else reads is left out. A desktop build with render.meshClusters, and any pair a
// Collider3D.displaced collides with, carries the whole file (the same collision on every platform); any other build
// carries one cut to render.displacementFallbackTriangles. It runs before the texture step, which then never sees a
// dropped map.
#include <algorithm>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

namespace fa::export_detail {
namespace {

struct Pair {
    displacement::Settings settings;
    bool collides = false;
};

bool is_scene_or_prefab(const std::string& f) { return f.ends_with(".scene.json") || f.ends_with(".prefab.json"); }

// The pairs of mesh and displacement of the project's scenes and prefabs, by the name of their file.
std::map<std::string, Pair> displaced_pairs(const std::vector<std::string>& files) {
    std::map<std::string, Pair> out;
    // A prefab instance may give the map and the prefab the mesh, so every document is loaded as soon as one names a map.
    const bool any = std::any_of(files.begin(), files.end(), [](const std::string& f) {
        if (!is_scene_or_prefab(f)) return false;
        const auto text = fs::read_text(f);
        return text && text->find("displacementMap") != std::string::npos;
    });
    if (!any) return out;
    for (const std::string& f : files) {
        if (!is_scene_or_prefab(f)) continue;
        World world;
        LoadReport ignored;  // validate says what is wrong with a scene
        if (f.ends_with(".prefab.json"))
            instantiate_prefab(world, f, kNullEntity, ignored);
        else
            load_scene_file(world, f);
        world.each<MeshRenderer>([&](Entity e, const MeshRenderer& mr) {
            const auto settings = displacement::settings_of(mr);
            if (!settings) return;
            if (!mr.material.empty() && displacement::material_moves_vertices(fs::normalize(mr.material))) return;
            Pair& pair = out[displacement::name_of(*settings)];
            pair.settings = *settings;
            const Collider3D* col = world.get<Collider3D>(e);
            if (col && col->displaced && (col->shape == ColliderShape3D::Mesh || col->shape == ColliderShape3D::Convex))
                pair.collides = true;
        });
    }
    return out;
}

bool names(const Json& j, const std::string& file, bool underMap) {
    if (j.is_string()) return !underMap && j.get_ref<const std::string&>().find(file) != std::string::npos;
    if (j.is_object()) {
        for (const auto& [key, value] : j.items())
            if (names(value, file, key == "displacementMap" || key.ends_with(".displacementMap"))) return true;
    } else if (j.is_array()) {
        for (const Json& value : j)
            if (names(value, file, underMap)) return true;
    }
    return false;
}

// The maps of `maps` that a shipped file reads for something other than displacement. By file name, so a doubt keeps one.
std::set<std::string> read_elsewhere(const std::vector<std::string>& files, const std::set<std::string>& maps) {
    static const std::set<std::string> kText = {".json", ".gltf", ".glb", ".js",  ".mjs", ".ts",  ".glsl", ".html",
                                                ".css",  ".txt",  ".csv", ".tmx", ".tsx", ".xml", ".atlas"};
    std::set<std::string> out;
    for (const std::string& f : files) {
        const std::string ext = fs::extension(f);
        if (f == assets::kManifestFile || !kText.contains(ext)) continue;
        const auto text = fs::read_text(f);
        if (!text) continue;
        for (const std::string& map : maps) {
            if (out.contains(map)) continue;
            const std::size_t slash = map.find_last_of('/');
            const std::string name = slash == std::string::npos ? map : map.substr(slash + 1);
            if (text->find(name) == std::string::npos) continue;
            if (ext == ".json" || ext == ".gltf") {
                const Json doc = Json::parse(*text, nullptr, false);
                if (!doc.is_discarded() && !names(doc, name, false)) continue;
            }
            out.insert(map);
        }
    }
    return out;
}

// Bytes of a packed file, written in the export's own folder.
Result<stdfs::path> staged_file(ExportAssets& ea, const std::string& name, const std::vector<std::uint8_t>& bytes) {
    const stdfs::path file = ea.cacheDir / fs::path_from_utf8(displacement::packed_path(name));
    std::string e;
    if (!write_file(file, std::string(bytes.begin(), bytes.end()), &e)) return make_error(e, "");
    return file;
}

// The file of a build that draws no clusters: the same surface, subdivided no further than its fallback holds. Kept in the
// export's cache under its name while it is what the key says.
Result<stdfs::path> coarse_file(ExportAssets& ea, const std::string& name, const Pair& pair,
                                const displacement::Options& options) {
    const auto key = displacement::content_key(pair.settings, options);
    if (!key) return key.error();
    const stdfs::path file = ea.cacheDir / fs::path_from_utf8(displacement::packed_path(name));
    if (const auto old = read_file(file)) {
        const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) -> Result<std::vector<std::uint8_t>> {
            if (offset > old->size() || n > old->size() - offset) return make_error("short file", "");
            return std::vector<std::uint8_t>(old->begin() + std::ptrdiff_t(offset),
                                             old->begin() + std::ptrdiff_t(offset + n));
        };
        const auto info = clusters::read_cluster_info(read, old->size(), name);
        if (info && info->key == *key) return file;
    }
    const auto baked = displacement::bake(pair.settings, options);
    if (!baked) return baked.error();
    return staged_file(ea, name, baked->bytes);
}

// The numbers of a packed file for the report.
void report_file(ExportReport& report, const std::string& name, const stdfs::path& file) {
    const auto bytes = read_file(file);
    if (!bytes) return;
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) -> Result<std::vector<std::uint8_t>> {
        if (offset > bytes->size() || n > bytes->size() - offset) return make_error("short file", "");
        return std::vector<std::uint8_t>(bytes->begin() + std::ptrdiff_t(offset),
                                         bytes->begin() + std::ptrdiff_t(offset + n));
    };
    const auto info = clusters::read_cluster_info(read, bytes->size(), name);
    if (!info) return;
    std::string shipped = displacement::packed_path(name);
    shipped.resize(shipped.size() - std::string_view(clusters::kClusterExtension).size());
    report.meshClusters.push_back({shipped, info->fileBytes, info->sourceTriangles, info->clusters.size(),
                                   info->coarsestTriangles, info->levels});
}

}  // namespace

Result<void> convert_displacement(ExportAssets& ea, bool server) {
    const auto project = load_project(generic(ea.project.dir));
    if (!project.ok()) return {};
    struct Root {  // the loaders read through fa::fs
        stdfs::path saved = fs::project_root();
        explicit Root(const stdfs::path& dir) { fs::set_project_root(dir); }
        ~Root() { fs::set_project_root(saved); }
    } root(ea.project.dir);
    const std::map<std::string, Pair> pairs = displaced_pairs(ea.files);
    if (pairs.empty()) return {};
    const bool drawsClusters = !ea.mobile() && ea.platform != "web" && project->renderMeshClusters;

    displacement::Options options;
    options.limits = assets_detail::project_import_limits_or_default(ea.project.dir);
    options.cancel = command_cancel_flag();

    std::set<std::string> maps, needed;
    for (const auto& [name, pair] : pairs) {
        maps.insert(fs::normalize(pair.settings.map));
        if (server && !pair.collides) continue;
        if (command_cancelled()) return err("export: cancelled");
        const bool whole = pair.collides || (!server && drawsClusters);
        options.maxTriangles =
            std::uint64_t(whole ? project->renderDisplacementTriangles : project->renderDisplacementFallbackTriangles);
        Result<stdfs::path> file = stdfs::path();
        if (whole) {
            const auto made = displacement::bake_to_cache(pair.settings, options);
            if (!made)
                file = made.error();
            else if (!made->bytes)
                file = ea.project.dir / fs::path_from_utf8(made->file);
            else
                file = staged_file(ea, name, *made->bytes);  // the project's cache could not be written
        } else {
            file = coarse_file(ea, name, pair, options);
        }
        if (command_cancelled()) return err("export: cancelled");
        if (!file) {
            ea.report.warnings.push_back(std::format("{} ships without its relief ({}): {} {}", pair.settings.mesh,
                                                     pair.settings.map, file.error().message, file.error().hint));
            needed.insert(fs::normalize(pair.settings.map));
            continue;
        }
        ea.replace("", displacement::packed_path(name), *file);
        report_file(ea.report, name, *file);
    }

    const std::set<std::string> elsewhere = read_elsewhere(ea.files, maps);
    for (const std::string& map : maps) {
        if (elsewhere.contains(map) || needed.contains(map)) continue;
        std::erase(ea.files, map);
        ea.project.staged.erase(map);
        if (auto assets = ea.manifest.find("assets"); assets != ea.manifest.end() && assets->is_object())
            assets->erase(map);
    }
    return {};
}

}  // namespace fa::export_detail
