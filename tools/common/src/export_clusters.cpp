// Cluster step of an export (render.meshClusters of factoria.json, the import setting `clusters` of assets.json): the
// .fclu of every shipped .glb and .gltf that can have one (fa/scene/mesh_cluster_model.h) is packed beside it as
// <model>.fclu. Desktop only: web and mobile builds leave them out. The file is cut from the project's model, so it is the
// same whatever the mesh step did to the shipped copy.
#include <algorithm>

#include "assets_internal.h"
#include "export_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/runtime/project.h"
#include "fa/scene/mesh_cluster_model.h"

namespace fa::export_detail {

Result<void> convert_clusters(ExportAssets& ea) {
    if (ea.mobile() || ea.platform == "web") return {};
    const auto project = load_project(generic(ea.project.dir));
    if (!project.ok() || !project->renderMeshClusters) return {};
    std::vector<std::string> models;
    for (const std::string& f : ea.files) {
        const std::string ext = fs::extension(f);
        if (assets::kind_of(f) == assets::AssetKind::Model && (ext == ".glb" || ext == ".gltf")) models.push_back(f);
    }
    std::sort(models.begin(), models.end());
    if (models.empty()) return {};
    const ImportLimits limits = assets_detail::project_import_limits_or_default(ea.project.dir);

    struct Root {  // the builder reads through fa::fs
        stdfs::path saved = fs::project_root();
        explicit Root(const stdfs::path& dir) { fs::set_project_root(dir); }
        ~Root() { fs::set_project_root(saved); }
    } root(ea.project.dir);

    for (const std::string& path : models) {
        std::string bad;
        const clusters::Mode mode = clusters::mode_of(assets::import_settings(ea.manifest, path), &bad);
        if (!bad.empty()) ea.report.warnings.push_back(path + ": " + bad);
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
