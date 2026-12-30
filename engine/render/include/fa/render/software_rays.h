#pragma once
// What the software rays of a renderer did (SceneSettings.softwareRays, docs/SOFTWARE_RAYS.md): game.render_stats
// "softwareRays".

#include <cstdint>

namespace fa::render {

struct SoftwareRaysStats {
    bool on = false;        // it has its buffers
    int instances = 0;      // meshes in the traced world
    int pages = 0;          // pages of the clipmaps that hold surface
    int updated = 0;        // pages composed again in the last frame that traced
    int pending = 0;        // pages still to compose
    int dropped = 0;        // pages that did not fit
    int instancesLost = 0;  // meshes past the limit
    int lightPages = 0;     // pages whose lit points were computed
    int unsettled = 0;      // pages whose lit points are still converging
    int fields = 0;         // meshes with a distance field
    int fieldsBuilding = 0;
    int fieldsLeft = 0;  // fields that did not fit the GPU's buffer
    std::uint64_t gpuBytes = 0, cpuBytes = 0, fieldBytes = 0;
};

}  // namespace fa::render
