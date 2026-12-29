// The coarse geometry rays trace for a model drawn as clusters (M129.4b2; docs/design/ARCHITECTURE_MESH_CLUSTERS.md,
// "Rays"): the cut of its cluster file at one error, read from the file's pages (never from what the GPU holds, so it does
// not change while pages stream) and uploaded as a mesh of its own, with the model's parts and materials. Used where the ray
// scene is collected.
#pragma once

#include "fa/core/import_limits.h"
#include "fa/scene/mesh_cluster_file.h"

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace fa::gpu {
class Device;
}

namespace fa::render {

struct MeshAsset;

// A model of no more source triangles than this is traced whole.
inline constexpr std::uint64_t kRayProxyFloorTriangles = 20'000;
// The error of a cut, in the model's units (metres), is not taken past this, whatever the share asked for.
inline constexpr float kRayProxyMaxError = 0.05f;
// An instance whose cut, at its scale, may be farther than this from what is drawn is traced whole; it is also the most
// a ray is lifted off the surface it leaves (past it a contact shows).
inline constexpr float kRayProxyMaxWorldError = 0.1f;

// The smallest error whose cut holds at most `budget` triangles; `maxError` when no smaller one does. Cluster c is in the
// cut of error t when its own error is at most t and the error of the group that replaces it is above t, as on the GPU.
float ray_cut_error(const clusters::FileInfo& info, std::uint64_t budget, float maxError);
// The clusters of that cut, in the order of the file.
std::vector<std::uint32_t> ray_cut(const clusters::FileInfo& info, float error);

class RayProxies {
public:
    struct Proxy {
        const MeshAsset* source = nullptr;
        std::unique_ptr<MeshAsset> mesh;  // null: rays trace the source
        std::uint64_t version = 0;        // of the source when it was made
        float error = 0.0f;               // of the cut, in the model's units
        std::uint64_t triangles = 0, sourceTriangles = 0;
    };
    RayProxies();
    ~RayProxies();
    RayProxies(const RayProxies&) = delete;
    RayProxies& operator=(const RayProxies&) = delete;

    // The share of a model's source triangles its proxy holds at most; 1 (the start): no proxies.
    float share() const { return share_; }
    void set_share(float share) { share_ = share; }
    // What is held for `mesh`, made as of now; nullptr when nothing was made yet or what was made is of another version.
    const Proxy* held(const MeshAsset& mesh) const;
    // Reads the file and uploads the cut (the first time a model is traced: as a mesh loads on first use). A model without
    // a cluster file, or small enough, gets a Proxy without a mesh, so that it is asked about once.
    const Proxy& make(gpu::Device& device, const MeshAsset& mesh, const ImportLimits& limits);
    // Takes what is held for `source` out: the caller drops what it built from the mesh, then destroys it with destroy().
    std::unique_ptr<MeshAsset> take(const MeshAsset* source);
    std::vector<const MeshAsset*> sources() const;
    // The triangles of the proxies held and of the models they stand for.
    void totals(std::uint64_t& triangles, std::uint64_t& sourceTriangles) const;
    static void destroy(gpu::Device& device, MeshAsset& mesh);
    void destroy_all(gpu::Device& device);  // nothing may use the meshes any more

private:
    std::unordered_map<const MeshAsset*, Proxy> entries_;  // only looked up, never walked in an order that matters
    float share_ = 1.0f;
};

}  // namespace fa::render
