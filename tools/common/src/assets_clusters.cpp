// The "clusters" report of assets.import and model.check (assets_clusters.h).

#include "assets_clusters.h"

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/scene/mesh_displacement.h"

namespace fa::assets_detail {
namespace {

constexpr const char* kOffFix =
    "Set \"render\": {\"meshClusters\": true} in factoria.json, or the model's import setting \"clusters\" to \"on\".";

bool is_gltf(const std::string& path) {
    const std::string extension = to_lower(fs::extension(path));
    return extension == ".glb" || extension == ".gltf";
}

bool ships_clusters(const std::string& projectDir) {
    const auto project = load_project(projectDir);
    return project.ok() && project->renderMeshClusters;
}

// The model's setting; the project root must already be the project.
clusters::Mode setting_of(const std::string& path, std::vector<std::string>& warnings) {
    std::string bad;
    const clusters::Mode mode = clusters::mode_of(assets::import_settings(path), &bad);
    if (!bad.empty()) warnings.push_back(path + ": " + bad);
    return mode;
}

}  // namespace

Json clusters_json(const clusters::ModelClusters& c) {
    Json j = Json::object();
    if (c.triangles > 0) j["triangles"] = c.triangles;  // 0: the model was not looked at
    if (!c.why.empty()) {
        j["why"] = c.why;
        j["fix"] = c.fix;
    } else if (c.clusters > 0) {
        j["clusters"] = c.clusters;
        j["levels"] = c.levels;
        j["coarsestTriangles"] = c.coarsestTriangles;
        j["rootClusters"] = c.rootClusters;
        j["bytes"] = c.fileBytes;
        j["pages"] = c.pages;
        if (!c.file.empty()) j["file"] = c.file;
    }
    return j;
}

void report_imported_clusters(const std::string& projectDir, const std::string& path, Json& details,
                              std::vector<std::string>& warnings) {
    if (!is_gltf(path)) return;
    ProjectRootGuard root(projectDir);
    const clusters::Mode mode = setting_of(path, warnings);
    const bool shipped = ships_clusters(projectDir);
    const clusters::Make make = shipped || mode == clusters::Mode::On ? clusters::Make::File : clusters::Make::Reasons;
    const auto made = clusters::cluster_model(path, mode, project_import_limits_or_default(projectDir),
                                              {command_cancel_flag()}, make);
    if (!made) {
        warnings.push_back("No cluster file was made: " + made.error().message + " " + made.error().hint);
        return;
    }
    Json report = clusters_json(*made);
    if (made->why.empty() && !shipped) {
        if (make == clusters::Make::Reasons) {
            report["why"] = "render.meshClusters of factoria.json is off, so no cluster file was made";
            report["fix"] = kOffFix;
        } else {
            report["note"] = "render.meshClusters of factoria.json is off, so an export leaves the file out.";
        }
    }
    warnings.insert(warnings.end(), made->warnings.begin(), made->warnings.end());
    if (!details.is_object()) details = Json::object();
    details["clusters"] = std::move(report);
}

Json check_model_clusters(const std::string& projectDir, const std::string& path) {
    ProjectRootGuard root(projectDir);
    if (!fs::exists(path))
        fail("not_found", "'" + path + "' does not exist.",
             "Give the project path of a model, e.g. \"assets/models/scan.glb\".");
    std::vector<std::string> warnings;
    const clusters::Mode mode = setting_of(path, warnings);
    const auto made = clusters::cluster_model(path, mode, project_import_limits_or_default(projectDir),
                                              {command_cancel_flag()}, clusters::Make::Numbers);
    if (!made) fail("invalid_document", "model.check: " + made.error().message, made.error().hint);
    warnings.insert(warnings.end(), made->warnings.begin(), made->warnings.end());
    Json result = Json::object({{"path", path}, {"clusters", clusters_json(*made)}});
    result["shipped"] = made->why.empty() && ships_clusters(projectDir);
    // A displacement map (MeshRenderer.displacementMap) does nothing on some models: said here, where the model is checked.
    if (const auto fit = displacement::can_displace(path, project_import_limits_or_default(projectDir)); !fit)
        result["displacement"] =
            Json::object({{"possible", false}, {"why", fit.error().message}, {"fix", fit.error().hint}});
    if (!warnings.empty()) result["warnings"] = warnings;
    Json steps = Json::array();
    if (!made->why.empty())
        steps.push_back(made->fix);
    else if (!result["shipped"].get<bool>())
        steps.push_back("Set \"render\": {\"meshClusters\": true} in factoria.json and an export packs the file.");
    result["nextSteps"] = steps;
    return result;
}

}  // namespace fa::assets_detail
