// Cluster step of an export (render.meshClusters of factoria.json, the import setting `clusters` of assets.json): the
// .fclu of every shipped .glb and .gltf that can have one (fa/scene/mesh_cluster_model.h) is packed beside it as
// <model>.fclu. Web and mobile builds, which draw no clusters, and builds with render.meshClusters off carry only those
// of the models a collider cuts its mesh from (Collider3D.meshError), so that it collides there as in the project. The
// file is cut from the project's model, so it is the same whatever the mesh step did to the shipped copy.
#include <algorithm>
#include <set>

#include "assets_internal.h"
#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/runtime/project.h"
#include "fa/scene/mesh_cluster_model.h"

namespace fa::export_detail {
namespace {

// The models that colliders name with a meshError above 0; "" when one gives the error and not the model (an override).
void collider_models(const Json& j, std::set<std::string>& out) {
    if (j.is_object()) {
        const auto error = j.find("meshError");
        if (error != j.end() && error->is_number() && error->get<double>() > 0.0) {
            const auto mesh = j.find("mesh");
            out.insert(mesh != j.end() && mesh->is_string() ? mesh->get<std::string>() : std::string());
        }
    }
    if (j.is_structured())
        for (const Json& v : j) collider_models(v, out);
}

}  // namespace

Result<void> convert_clusters(ExportAssets& ea) {
    const auto project = load_project(generic(ea.project.dir));
    if (!project.ok()) return {};
    const bool drawn = !ea.mobile() && ea.platform != "web";
    std::set<std::string> colliders;
    struct Root {  // the builder reads through fa::fs
        stdfs::path saved = fs::project_root();
        explicit Root(const stdfs::path& dir) { fs::set_project_root(dir); }
        ~Root() { fs::set_project_root(saved); }
    } root(ea.project.dir);
    for (const std::string& f : ea.files) {
        if (fs::extension(f) != ".json") continue;
        const auto text = fs::read_text(f);
        if (!text || text->find("\"meshError\"") == std::string::npos) continue;
        const Json parsed = Json::parse(*text, nullptr, false);
        if (!parsed.is_discarded()) collider_models(parsed, colliders);
    }
    const bool every = drawn && project->renderMeshClusters;
    if (!every && colliders.empty()) return {};
    std::vector<std::string> models;
    for (const std::string& f : ea.files) {
        const std::string ext = fs::extension(f);
        if (assets::kind_of(f) == assets::AssetKind::Model && (ext == ".glb" || ext == ".gltf") &&
            (every || colliders.contains("") || colliders.contains(f)))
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
        if (colliders.contains(path) || colliders.contains("")) mode = clusters::Mode::On;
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
            if (mode == clusters::Mode::On && (colliders.contains(path) || !colliders.contains("")))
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
