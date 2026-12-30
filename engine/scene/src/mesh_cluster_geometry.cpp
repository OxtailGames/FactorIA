// The collision geometry of a model's clusters (mesh_cluster_model.h, Collider3D.meshError): the clusters of one cut,
// welded. Nothing here but the file and whole-number and single-rounding float steps, so it is the same everywhere.
#include <array>
#include <bit>
#include <map>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/mesh_cluster_model.h"

namespace fa::clusters {

Result<std::shared_ptr<const MeshGeometry>> cluster_geometry(const std::string& model, float maxError,
                                                             const ImportLimits& limits, bool exportedGame) {
    // An export packs the file beside its model, which it may have packed in another form. A project's own file is the
    // one an export of it would pack, whatever lies beside the model there.
    std::string file = model + kClusterExtension;
    if (exportedGame) {
        if (!fs::exists(file))
            return Error{
                "the game's package has no '" + file + "'",
                "The command model.check on the model in the project says whether it can have clusters: one that "
                "cannot "
                "(few triangles, for example) always collides with its own mesh. If it can, export the game again: an "
                "export packs the file of every model that a scene or a prefab gives a meshError (one that only a "
                "script sets has it on desktop with render.meshClusters true)."};
    } else {
        const auto made = cluster_model(model, Mode::On, limits);
        if (!made) return made.error();
        if (made->file.empty()) return Error{made->why, made->fix};
        file = made->file;
        if (made->built)
            FA_INFO("physics", "Collider3D.meshError made the cluster file of '{}' for its collider ({})", model, file);
    }
    const std::int64_t size = fs::file_size(file);
    const Reader read = [&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); };
    auto info = read_cluster_info(read, size < 0 ? 0 : std::uint64_t(size), file);
    if (!info) return Error{"its cluster file is damaged: " + info.error().message, kImportAgain};
    // A skinned model's clusters are its bind pose, which is not where it stands when it is drawn.
    if (info->attributes & kHasSkin)
        return Error{"it is skinned", "Leave meshError at 0: a skinned model collides with its own mesh."};

    std::vector<std::vector<std::uint32_t>> byPage(info->pages.size());
    for (const std::uint32_t c : cut_at(*info, maxError))
        if (info->slots[c].page < byPage.size()) byPage[info->slots[c].page].push_back(c);
    auto out = std::make_shared<MeshGeometry>();
    std::map<std::array<std::uint32_t, 3>, std::uint32_t> welded;  // by the bits of the position
    std::vector<std::uint32_t> local;
    for (std::uint32_t page = 0; page < byPage.size(); ++page) {
        if (byPage[page].empty()) continue;
        const auto bytes = read_cluster_page(read, *info, page, file);
        if (!bytes) return Error{"its cluster file is damaged: " + bytes.error().message, kImportAgain};
        for (const std::uint32_t c : byPage[page]) {
            const auto decoded = decode_cluster(*info, *bytes, c);
            if (!decoded) return Error{"its cluster file is damaged: " + decoded.error().message, kImportAgain};
            local.clear();
            for (const Vec3& p : decoded->positions) {
                const std::array<std::uint32_t, 3> key{std::bit_cast<std::uint32_t>(p.x),
                                                       std::bit_cast<std::uint32_t>(p.y),
                                                       std::bit_cast<std::uint32_t>(p.z)};
                const auto [at, added] = welded.try_emplace(key, std::uint32_t(out->positions.size()));
                if (added) out->positions.push_back(p);
                local.push_back(at->second);
            }
            for (const std::uint8_t i : decoded->triangles) out->indices.push_back(local[i]);
        }
    }
    if (out->indices.empty()) return Error{"its cluster file is empty", kImportAgain};
    out->bmin = out->bmax = out->positions.front();
    for (const Vec3& p : out->positions) {
        out->bmin = min(out->bmin, p);
        out->bmax = max(out->bmax, p);
    }
    return std::shared_ptr<const MeshGeometry>(std::move(out));
}

}  // namespace fa::clusters
