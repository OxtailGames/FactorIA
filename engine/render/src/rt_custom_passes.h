// The passes of the custom materials at ray hits (M125, docs/design/ARCHITECTURE_RT_SCENE.md, "Custom materials at a hit").
// Once a frame the ray tracing scene offers its items with a custom material (plan): at most `maxPasses` materials, the
// nearest first, get a pass of their own, made from their surface(). A `_custom` kernel then records the hits of those
// materials in the hit buffer (hits), and dispatch() runs one compute pass per material over it.
#pragma once

#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "gpu/device.h"
#include "render_internal.h"
#include "rt_scene.h"

namespace fa::render {

// The values of the frame a material's surface() may read (the compute shader's fa_rt_frame block).
struct RtCustomFrame {
    float time = 0.0f;
    float weather[4]{};
    float weather2[4]{};
    bool linear = false;
};

class RtCustomMaterials {
public:
    void set_frame(const RtCustomFrame& frame) { frame_ = frame; }
    // Gives each use the pass of its material (-1: none, its hits keep the constants) and appends its values to `values`
    // (4 floats per row). A material and its textures are one pass; the values of its params go per row. The pointers of
    // the uses are only read here.
    void plan(std::vector<RtCustomUse>& uses, std::vector<float>& values, int maxPasses, Assets& assets, Gpu& gpu);
    int passes() const { return int(slots_.size()); }
    int dropped() const { return dropped_; }  // materials the last plan() left out because of the limit
    int failed() const { return failed_; }    // materials whose surface() cannot run at a hit
    // The storage view of the hit buffer, made or grown to `bytes`; invalid when the device could not make it.
    gpu::View hits(Gpu& gpu, std::uint64_t bytes);
    // One compute pass per material over the `capacity` records of the band in `hits`. Returns the passes recorded.
    // `camera`: the position of the view that traced (fa_camera_pos of the materials).
    int dispatch(Gpu& gpu, gpu::CommandList& list, gpu::View hits, gpu::View rows, std::uint32_t capacity,
                 const std::string& name, const Vec3& camera) const;
    // The buffer behind hits(): also the arguments of the indirect dispatches.
    gpu::Buffer hit_buffer() const { return hits_; }
    void release(Gpu& gpu);
    bool empty() const { return !hits_.id && twins_.empty(); }

private:
    // The compute shader of one material's surface(), made on first use and again when the material builds again.
    struct Twin {
        int generation = -1;
        bool ok = false;
        bool broken = false;   // it has a surface() that cannot run here
        bool pending = false;  // its compile is still running
        MaterialProgram program{};
    };
    struct Slot {
        const MaterialAsset* material = nullptr;
        const Twin* twin = nullptr;
        std::vector<TextureAsset*> textures;
    };
    const Twin& twin_of(MaterialAsset& material, Assets& assets, Gpu& gpu);

    RtCustomFrame frame_{};
    std::map<std::string, Twin> twins_;  // by material path
    std::vector<Slot> slots_;
    // What had a pass in the last plan (rt_custom_rank). Only compared, never read through.
    std::set<std::pair<const MaterialAsset*, std::vector<TextureAsset*>>> had_;
    TextureAsset* white_ = nullptr;  // for a texture that has no image
    int dropped_ = 0, failed_ = 0;
    bool warnedLimit_ = false;
    bool warnedHits_ = false;
    gpu::Buffer hits_{};
    gpu::View hitsView_{};
    std::uint64_t hitsBytes_ = 0;
};

}  // namespace fa::render
