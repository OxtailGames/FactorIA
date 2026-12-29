#pragma once
// The clusters of a glTF model (M129.2; docs/assets/ASSETS_MESH_CLUSTERS.md): whether it can have them, and the .fclu
// file in the project's cache, made again only when the model, the builder or the file format changed. One file holds
// every node and primitive of the model as the nodes place them; its parts are the model's materials.

#include <atomic>
#include <cstdint>
#include <string>
#include <memory>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_geometry.h"

namespace fa::clusters {

// The import setting "clusters" of a model (assets.json).
enum class Mode { Auto, On, Off };
// "auto" clusters a model from this many triangles: below it the whole mesh and its levels of detail are cheap.
inline constexpr std::uint64_t kAutoTriangles = 100'000;

// The mode an asset's merged import settings ask for. A value that is none of the three gives Auto and `warning`.
Mode mode_of(const Json& importSettings, std::string* warning = nullptr);

struct ModelClusters {
    std::string why, fix;  // why the model has no clusters and how to change that; both empty when it can have them
    std::string file;      // the cache file (project-relative); empty when nothing was made
    std::uint64_t triangles = 0;  // as the model's nodes place them
    std::uint64_t clusters = 0, coarsestTriangles = 0, fileBytes = 0;
    std::uint32_t levels = 0, rootClusters = 0, pages = 0;
    bool built = false;  // false: the cache had it, or nothing was made
    std::vector<std::string> warnings;
};

// Where a model's file is kept.
std::string cache_path(std::string_view model);

// An export packs a model's file as <model> + this, beside the model itself.
inline constexpr const char* kClusterExtension = ".fclu";
// How to get a model's cluster file (made or rebuilt): the advice of the messages.
inline constexpr const char* kImportAgain =
    "Import the model again with assets.import while render.meshClusters is true: `path` the model, `overwrite` true, "
    "`source` the file it came from (or the model's own path).";

// How far cluster_model goes. Reasons: only whether the model can have clusters; nothing is loaded, built or written.
// Numbers: what the file would hold, from the cache when it has it, and nothing is written. File: the cache file.
// Cached: the cache file when it holds this model as it is now (`file`), else why it does not; nothing is built.
enum class Make { Reasons, Numbers, File, Cached };

// `model` is a project-relative path. A model that cannot have clusters is an answer (`why`), not an error. Reads through
// fa::fs; the build runs on the job workers and the calling thread, so it is not for the main thread of a running game.
Result<ModelClusters> cluster_model(const std::string& model, Mode mode, const ImportLimits& limits,
                                    const BuildOptions& options = {}, Make make = Make::File);

// The cut of `model`'s clusters within `maxError` metres of it (cut_at) as collision geometry, with the vertices that
// clusters share made one: the same bytes on every platform. In a project the file is the cache's, made here first when
// the cache does not hold the model as it is (on the calling thread and the job workers, whatever the import setting,
// with a log line). In an exported game it is <model>.fclu beside the model and nothing is made. Fails, saying why, when
// the cut cannot be made: a model that cannot have clusters, a package without the file, a damaged file.
Result<std::shared_ptr<const MeshGeometry>> cluster_geometry(const std::string& model, float maxError,
                                                             const ImportLimits& limits, bool exportedGame);

}  // namespace fa::clusters
