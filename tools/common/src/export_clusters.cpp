// Cluster step of an export (render.meshClusters of factoria.json, the import setting `clusters` of assets.json): the
// .fclu of every shipped .glb and .gltf that can have one (fa/scene/mesh_cluster_model.h) is packed beside it as
// <model>.fclu. Web and mobile builds, which draw no clusters, and builds with render.meshClusters off carry only those
// of the models a collider cuts its mesh from (Collider3D.meshError), so that it collides there as in the project. The
// file is cut from the project's model, so it is the same whatever the mesh step did to the shipped copy.
#include <algorithm>
#include <map>
#include <set>

#include "assets_internal.h"
#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

namespace fa::export_detail {
namespace {

// The models that colliders name beside a meshError above 0.
void named_models(const Json& j, std::set<std::string>& out) {
    if (j.is_object()) {
        const auto error = j.find("meshError");
        const auto mesh = j.find("mesh");
        if (error != j.end() && error->is_number() && error->get<double>() > 0.0 && mesh != j.end() &&
            mesh->is_string())
            out.insert(mesh->get<std::string>());
    }
    if (j.is_structured())
        for (const Json& v : j) named_models(v, out);
}

// The entries that instance a prefab and change a collider of it: one may give the error and the prefab the model, or
// the other way round.
void changed_instances(const Json& j, std::map<std::string, Json>& out) {
    if (j.is_object()) {
        const auto prefab = j.find("prefab");
        if (prefab != j.end() && prefab->is_string()) {
            const auto changes = [&](const char* key) {
                const auto at = j.find(key);
                return at != j.end() && at->dump().find("\"Collider3D\"") != std::string::npos;
            };
            if (changes("components") || changes("overrides")) out.emplace(j.dump(), j);
        }
    }
    if (j.is_structured())
        for (const Json& v : j) changed_instances(v, out);
}

// Every model a collider of the project's scenes and prefabs cuts its mesh from.
std::set<std::string> collider_models(const std::vector<std::string>& files) {
    std::set<std::string> out;
    std::vector<Json> parsed;
    bool used = false;
    for (const std::string& f : files) {
        if (fs::extension(f) != ".json") continue;
        const auto text = fs::read_text(f);
        if (!text) continue;
        const bool error = text->find("\"meshError\"") != std::string::npos;
        if (!error &&
            (text->find("\"prefab\"") == std::string::npos || text->find("\"Collider3D\"") == std::string::npos))
            continue;
        Json doc = Json::parse(*text, nullptr, false);
        if (doc.is_discarded()) continue;
        if (error) named_models(doc, out);
        used = used || error;
        parsed.push_back(std::move(doc));
    }
    if (!used) return out;  // no file gives an error: nothing is merged
    std::map<std::string, Json> instances;
    for (const Json& doc : parsed) changed_instances(doc, instances);
    World world;
    for (auto& [key, entry] : instances) {
        const std::string prefab = entry["prefab"].get<std::string>();
        entry.erase("prefab");
        LoadReport ignored;  // validate says what is wrong with a scene
        instantiate_prefab(world, prefab, kNullEntity, ignored, entry);
        world.each<Collider3D>([&](Entity, const Collider3D& col) {
            if (col.meshError > 0.0f && !col.mesh.empty()) out.insert(col.mesh);
        });
        world.clear();
    }
    return out;
}

}  // namespace

Result<void> convert_clusters(ExportAssets& ea) {
    const auto project = load_project(generic(ea.project.dir));
    if (!project.ok()) return {};
    const bool drawn = !ea.mobile() && ea.platform != "web";
    struct Root {  // the builder reads through fa::fs
        stdfs::path saved = fs::project_root();
        explicit Root(const stdfs::path& dir) { fs::set_project_root(dir); }
        ~Root() { fs::set_project_root(saved); }
    } root(ea.project.dir);
    const std::set<std::string> colliders = collider_models(ea.files);
    const bool every = drawn && project->renderMeshClusters;
    if (!every && colliders.empty()) return {};
    std::vector<std::string> models;
    for (const std::string& f : ea.files) {
        const std::string ext = fs::extension(f);
        if (assets::kind_of(f) == assets::AssetKind::Model && (ext == ".glb" || ext == ".gltf") &&
            (every || colliders.contains(f)))
            models.push_back(f);
    }
    std::sort(models.begin(), models.end());
    if (models.empty()) return {};
    const ImportLimits limits = assets_detail::project_import_limits_or_default(ea.project.dir);

    for (const std::string& path : models) {
        std::string bad;
        clusters::Mode mode = clusters::mode_of(assets::import_settings(ea.manifest, path), &bad);
        if (!bad.empty()) ea.report.warnings.push_back(path + ": " + bad);
        // A collider's cut needs the file whatever the setting says about drawing, as it does in the project; one made
        // from the shipped copy of the model could differ.
        if (colliders.contains(path)) mode = clusters::Mode::On;
        // With render.meshClusters off an import makes the file only of a model set to "on": the same here.
        if (!project->renderMeshClusters && mode != clusters::Mode::On) continue;
        const auto made = clusters::cluster_model(path, mode, limits, {command_cancel_flag()});
        if (command_cancelled()) return err("export: cancelled");
        if (!made) {
            ea.report.warnings.push_back(path + " ships without clusters: " + made.error().message + " " +
                                         made.error().hint);
            continue;
        }
        ea.report.warnings.insert(ea.report.warnings.end(), made->warnings.begin(), made->warnings.end());
        if (made->file.empty()) {
            // Only a model that asked for them is worth a warning: most models have none and that is as it should be.
            if (mode == clusters::Mode::On)
                ea.report.warnings.push_back(path + " has no clusters: " + made->why + ". " + made->fix);
            continue;
        }
        ea.replace("", path + clusters::kClusterExtension, ea.project.dir / fs::path_from_utf8(made->file));
        ea.report.meshClusters.push_back(
            {path, made->fileBytes, made->triangles, made->clusters, made->coarsestTriangles, made->levels});
    }
    return {};
}

}  // namespace fa::export_detail
