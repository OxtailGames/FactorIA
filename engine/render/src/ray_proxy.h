// The coarse geometry rays trace for a model drawn as clusters (M129.4b2; docs/design/ARCHITECTURE_MESH_CLUSTERS.md,
// "Rays"): the cut of its cluster file at one error, read from the file's pages (never from what the GPU holds, so it does
// not change while pages stream) and uploaded as a mesh of its own, with the model's parts and materials. A job reads the
// file and lays the vertices out; where the ray scene is collected only the upload is done, a bounded amount a frame.
#pragma once

#include "fa/core/import_limits.h"
#include "fa/core/jobs.h"
#include "fa/scene/mesh_cluster_file.h"

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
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
// What one frame uploads of the proxies jobs have made (the first one whatever its size).
inline constexpr std::size_t kRayProxyUploadBytes = std::size_t(8) << 20;

// The smallest error whose cut holds at most `budget` triangles; `maxError` when no smaller one does. Cluster c is in the
// cut of error t when its own error is at most t and the error of the group that replaces it is above t, as on the GPU.
float ray_cut_error(const clusters::FileInfo& info, std::uint64_t budget, float maxError);
// The clusters of that cut, in the order of the file.
std::vector<std::uint32_t> ray_cut(const clusters::FileInfo& info, float error);

struct RayProxyWork;  // what a job reads and fills (ray_proxy.cpp)

class RayProxies {
public:
    struct Proxy {
        const MeshAsset* source = nullptr;
        std::unique_ptr<MeshAsset> mesh;  // null: rays trace the source (or it is being made)
        std::uint64_t version = 0;        // of the source when it was asked for
        float error = 0.0f;               // of the cut, in the model's units
        std::uint64_t triangles = 0, sourceTriangles = 0;
        // While a job makes it.
        std::shared_ptr<RayProxyWork> work;
        jobs::Handle job;
        // A source traced whole because its cluster file was missing, old or unreadable: the file and its time then,
        // so that another one is taken up.
        std::string file;
        std::int64_t fileTime = -1;
        bool pending() const { return work != nullptr; }
    };
    RayProxies();
    ~RayProxies();
    RayProxies(const RayProxies&) = delete;
    RayProxies& operator=(const RayProxies&) = delete;

    // The share of a model's source triangles its proxy holds at most; 1 (the start): no proxies.
    float share() const { return share_; }
    void set_share(float share) { share_ = share; }
    // What is held for `mesh`, made or being made; nullptr when it was not asked for or what there is is of another
    // version.
    const Proxy* held(const MeshAsset& mesh) const;
    // Asks for the proxy of `mesh` (the first time it is traced): a job reads the file. A model that can have none (no
    // cluster file, wind, a skin, morph targets) gets a Proxy without a mesh at once, so that it is asked about once.
    const Proxy& ask(const MeshAsset& mesh, const ImportLimits& limits);
    // Once a frame, on the render thread: uploads what jobs have finished, at most kRayProxyUploadBytes (at least one
    // model), in the order they were asked for, and forgets the answers whose cluster file has changed (looked at every
    // kRayProxyWatchFrames calls).
    void update(gpu::Device& device);
    // Blocks until no job is running for a proxy; update() then adopts them.
    void wait() const;
    // Takes what is held for `source` out: the caller drops what it built from the mesh, then destroys it with destroy().
    // A job still running for it finishes on its own and its result is dropped.
    std::unique_ptr<MeshAsset> take(const MeshAsset* source);
    std::vector<const MeshAsset*> sources() const;
    // The triangles of the proxies held and of the models they stand for.
    void totals(std::uint64_t& triangles, std::uint64_t& sourceTriangles) const;
    static void destroy(gpu::Device& device, MeshAsset& mesh);
    void destroy_all(gpu::Device& device);  // nothing may use the meshes any more

private:
    // The upload of one finished job into `e`; the bytes it took.
    std::size_t adopt(gpu::Device& device, Proxy& e);

    std::unordered_map<const MeshAsset*, Proxy> entries_;  // only looked up, never walked in an order that matters
    std::vector<const MeshAsset*> queue_;                  // the pending ones, in the order they were asked for
    std::uint32_t updates_ = 0;
    float share_ = 1.0f;
};

inline constexpr std::uint32_t kRayProxyWatchFrames = 30;

}  // namespace fa::render
