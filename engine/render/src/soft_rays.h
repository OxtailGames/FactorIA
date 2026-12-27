#pragma once
// The software rays of a renderer (SceneSettings.softwareRays; docs/design/ARCHITECTURE_SOFTWARE_RAYS.md): the world the rays trace
// (soft_world.h, fed here from the scene), its buffers on the GPU, the fields of the meshes, and the passes of one camera:
//   soft-update  the upload of what changed and the lit points of the pages listed this frame (once a frame)
//   soft-gather  one ray per 2x2 pixels, then the engine's denoiser
// and the draw that adds the result inside the main pass (shaders/softrays.glsl). Nothing is made while the setting is off.

#include <atomic>
#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/mesh_sdf.h"
#include "frame_graph.h"
#include "gpu/device.h"
#include "postprocess.h"
#include "renderer_ssao.h"
#include "renderer_ssgi.h"
#include "rt_denoise.h"
#include "soft_world.h"

namespace fa {
class World;
class TerrainSampler;
}  // namespace fa

namespace fa::render {

class Assets;
class Gpu;
class RenderScene;
class TransientTargets;
struct MeshAsset;

// What the passes of one camera need.
struct SoftFrame {
    SsaoCamera camera;
    Mat4 view;  // world -> view of this frame
    PrepassRef prepass, albedo, material;
    PrepassRef velocity;        // optional (VelocityRef): the denoiser's history follows moved surfaces
    int width = 0, height = 0;  // of the camera's images
    std::uint64_t camKey = 0, frame = 0;
    DenoiseCamera denoise;
    const SsgiAmbient* ambient = nullptr;  // read when the passes execute; must outlive the graph
    std::function<void()> prepare;         // run by each compute pass before it reads `ambient`
    std::vector<ResourceId> reads;         // what those passes come after (the sky's bake)
    int debug = 0;                         // 0 none, 1 the fields, 2 the clipmap, 3 the lit points
};

// What the main pass draws once the passes are declared.
struct SoftApply {
    bool valid = false;
    ResourceId signal;  // the denoised light, or the debug picture; the main pass lists it in its reads
    bool transient = false;  // `signal` is a transient of `targets`, else the imported image `view`
    gpu::View view{};
    PrepassRef prepass, albedo, material;
    const SsgiAmbient* ambient = nullptr;
    float to_world[3][4] = {};
    float cam[4] = {};
    float lean[4] = {};
    int width = 0, height = 0;
    int debug = 0;
};

// What the last frame did (game.render_stats "softwareRays").
struct SoftStats {
    bool on = false;
    int instances = 0, pages = 0, updated = 0, pending = 0, dropped = 0, instancesLost = 0;
    int lightPages = 0;  // pages whose lit points were computed this frame
    int unsettled = 0;
    int fields = 0, fieldsBuilding = 0, fieldsLeft = 0;  // left: not on the GPU (its buffer is full)
    std::uint64_t gpuBytes = 0, cpuBytes = 0, fieldBytes = 0;
};

class SoftRays {
public:
    SoftRays();
    ~SoftRays();
    SoftRays(const SoftRays&) = delete;
    SoftRays& operator=(const SoftRays&) = delete;

    // Compute shaders and an RGBA16F image they can write; `why` says what is missing.
    static bool supported(const gpu::Device& device, std::string* why = nullptr);

    // The world of this frame, from the scene's meshes, terrains and lights. Call once a frame before add_passes;
    // `sceneKey` changing empties it.
    void update_world(World& world, const RenderScene& scene, Vec3 eye, bool linear, std::uint64_t sceneKey,
                      std::uint64_t frame);
    bool world_current(std::uint64_t frame) const { return worldFrame_ == frame; }
    // Declares the passes of one camera. False: nothing is drawn (the shaders or images could not be made; logged once).
    bool add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, RtDenoiser& denoiser, const SoftFrame& f,
                    int* drawCalls, const std::string& job, SoftApply* out);
    // Inside the main pass, over the camera's viewport.
    void draw_apply(gpu::CommandList& list, Gpu& gpu, const SoftApply& apply, const PassContext& pc,
                    const TransientTargets& targets, const TargetFormat& format, int* drawCalls);

    bool active() const { return table_.id != 0; }  // it has buffers
    // Frees the images of the cameras that drew nothing for a frame.
    void sweep(std::uint64_t frame);
    // Destroys everything made on the GPU and forgets the world; call while the graphics context is open.
    void release();

    SoftStats stats() const;
    const soft::ClipWorld& world() const { return clip_; }  // tests

private:
    struct Field {
        std::uint64_t version = 0;  // MeshAsset::geometryVersion it was made from
        std::uint64_t used = 0;     // the last frame the mesh was in the scene
        sdf::Mode mode = sdf::Mode::Auto;
        bool box = false;     // the mesh is its own box (cube, plane, quad)
        bool failed = false;  // no geometry, or nothing to build from
        std::shared_ptr<const sdf::MeshSdf> field;
        std::shared_ptr<struct Build> build;  // while a job makes it
        std::uint32_t offset = soft::kNoField, words = 0;
    };
    struct CamImage {
        std::uint64_t key = 0, used = 0;
        gpu::Image image{};
        gpu::View storage{}, texture{};
        int width = 0, height = 0;
    };

    const Field* field_of(World& world, const MeshAsset& mesh, std::uint64_t frame, int& loads);
    bool make_shaders(Gpu& gpu);
    bool make_buffers(gpu::Device& device);
    void upload(gpu::CommandList& list);
    CamImage* image_of(const SoftFrame& f);
    void destroy(CamImage& img);

    soft::ClipWorld clip_;
    std::vector<std::unique_ptr<TerrainSampler>> samplers_;
    std::unordered_map<std::string, Field> fields_;
    std::vector<std::uint32_t> fieldUpload_;  // words of the fields to copy this frame
    std::uint32_t fieldUploadAt_ = 0;         // where in the field buffer they go
    std::uint32_t fieldUsed_ = 0;             // words handed out
    bool fieldsFull_ = false;
    int fieldsBuilding_ = 0, fieldsLeft_ = 0;
    std::uint64_t worldFrame_ = ~std::uint64_t(0), sceneKey_ = 0;
    bool everything_ = true;  // the buffers are new: the table, the instances and the lights go whole
    bool pendingUpload_ = false;
    std::vector<soft::CacheEntry> lightList_;

    gpu::Device* device_ = nullptr;
    Gpu* gpu_ = nullptr;
    int state_ = 0;  // shaders: 0 not made yet, 1 made, -1 failed
    gpu::Shader lightShader_{}, gatherShader_{}, applyShader_{};
    struct ApplyPipeline {
        TargetFormat format;
        int kind = 0;  // 0 add, 1 subtract, 2 replace (the debug view)
        gpu::Pipeline pipeline{};
    };
    std::vector<ApplyPipeline> pipelines_;
    gpu::Buffer table_{}, pool_{}, inst_{}, lights_{}, field_{}, cache_{}, next_{}, list_{}, staging_{};
    gpu::View tableView_{}, poolView_{}, instView_{}, lightView_{}, fieldView_{}, cacheView_{}, nextView_{},
        listView_{};
    std::vector<std::uint8_t> bytes_;  // the staging buffer's contents of this frame
    std::vector<CamImage> images_;
    bool warned_ = false;
    int lightPages_ = 0;
};

}  // namespace fa::render
