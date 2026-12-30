#pragma once
// The software rays of a renderer (SceneSettings.softwareRays; docs/design/ARCHITECTURE_SOFTWARE_RAYS.md): the world the rays trace
// (soft_world.h, fed here from the scene), its buffers on the GPU, the fields of the meshes, and the passes of one camera:
//   soft-update  the upload of what changed and the lit points of the pages listed this frame (once a frame)
//   soft-gather  one ray per 2x2 pixels, then the engine's denoiser
//   soft-probes  instead of soft-gather for SceneSettings.globalIllumination "gather" (M126.4; soft_probes in the shader):
//                a probe for each tile of the screen, its rays, then the value of every pixel from the probes around it
// and the draw that adds the result inside the main pass (shaders/softrays.glsl). Nothing is made while the setting is off.

#include <atomic>
#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"
#include "fa/render/software_rays.h"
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
struct SceneMesh;
struct GpuRayScene;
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
    bool fine = false;                     // SceneSettings.softwareRays "high": one ray for each 2x2 pixels, not 4x4
    int gather = 0;       // a GatherQuality above Off: probes on the screen (M126.4) instead of those rays
    bool raw = false;     // with `gather`: a value for every pixel, unfiltered (DLSS Ray Reconstruction)
    bool glossy = false;  // with `gather`: rough surfaces reflect it (no ReflectionProbe gives them their own)
    float skyTop[3] = {}, skyHorizon[3] = {};  // the sky a surface reflects where there is no skybox (fa_env_sky)
};

// What the main pass draws once the passes are declared.
struct SoftApply {
    bool valid = false;
    ResourceId signal;       // the denoised light, or the debug picture; the main pass lists it in its reads
    bool transient = false;  // `signal` is a transient of `targets`, else the imported image `view`
    gpu::View view{};
    PrepassRef prepass, albedo, material;
    const SsgiAmbient* ambient = nullptr;
    float to_world[3][4] = {};
    float cam[4] = {};
    float lean[4] = {};
    int width = 0, height = 0;
    int debug = 0;
    bool blocks = false;  // `signal` holds one value per 2x2 block, at its first pixel: the apply spreads it
    bool glossy = false;
    float skyTop[3] = {}, skyHorizon[3] = {};
};

using SoftStats = SoftwareRaysStats;

class SoftRays {
public:
    SoftRays();
    ~SoftRays();
    SoftRays(const SoftRays&) = delete;
    SoftRays& operator=(const SoftRays&) = delete;

    // Compute shaders and an RGBA16F image they can write; `why` says what is missing.
    static bool supported(const gpu::Device& device, std::string* why = nullptr);

    // The world of this frame, from the scene's meshes, the records of the GPU scene, terrains and lights. Call once a frame before add_passes;
    // `sceneKey` changing empties it.
    void update_world(World& world, const RenderScene& scene, Vec3 eye, bool linear, std::uint64_t sceneKey,
                      std::uint64_t frame, bool emitters = false, const GpuRayScene* gpuScene = nullptr);
    // Where the fields of the meshes are made: jobs, in any case. `exact` (a replay, a headless run) waits for them in the
    // frame that asks, so the same calls give the same pictures on every machine; else a frame takes the ones that are done
    // and reads the geometry of one mesh at most.
    void set_exact(bool exact) { exact_ = exact; }
    // The frames are a replay's or a headless run's: what is drawn must not depend on when a job ends.
    bool exact() const { return exact_; }
    std::uint64_t records_walked() const { return walked_; }  // records put in the world one by one, so far (tests)
    // Some mesh of the last world has no field yet, or one that is not on the GPU. finish() makes the next update_world
    // wait for every field, also those of runtime meshes that keep changing (a capture calls it, then draws).
    bool loading() const { return loading_ > 0; }
    void finish() { finish_ = true; }
    // A frame no camera traced in: nothing is awaited.
    void idle() { loading_ = 0; }
    bool world_current(std::uint64_t frame) const { return worldFrame_ == frame; }
    // Declares the passes of one camera. False: nothing is drawn (the shaders or images could not be made; logged once).
    bool add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, RtDenoiser& denoiser, const SoftFrame& f,
                    int* drawCalls, const std::string& job, SoftApply* out);
    // Inside the main pass, over the camera's viewport.
    void draw_apply(gpu::CommandList& list, Gpu& gpu, const SoftApply& apply, const PassContext& pc,
                    const TransientTargets& targets, const TargetFormat& format, int* drawCalls);

    bool active() const { return table_.id != 0; }  // it has buffers
    // The probes of "gather" could not be made (their shaders, or the buffers of a camera's size): the renderer draws
    // the next technique down until the game's image is made again (forget_targets). release() keeps it.
    bool gather_failed() const { return gatherFailed_; }
    void forget_targets() { gatherFailed_ = false; }
    void set_refuse_probes(bool refuse) { refuseProbes_ = refuse; }  // for tests: the GPU refuses new probe buffers
    // Frees the images of the cameras that drew nothing for a frame.
    void sweep(std::uint64_t frame);
    // Destroys everything made on the GPU and forgets the world; call while the graphics context is open.
    void release();

    SoftStats stats() const;
    const soft::ClipWorld* world() const { return clip_.get(); }  // tests; null while nothing is traced

private:
    struct Field {
        std::string name;  // the mesh's key: the entry is of this mesh only while that is its key
        std::uint64_t nameHash = 0;
        std::uint64_t version = 0;  // MeshAsset::geometryVersion + 1 it was made from (0: not made)
        std::uint64_t wanted = 0;   // the same, as last seen
        std::uint64_t changed = 0;  // the frame `wanted` last changed (0: it never has)
        std::uint64_t used = 0;     // the last frame the mesh was in the scene
        sdf::Mode mode = sdf::Mode::Auto;
        bool box = false;     // the mesh is its own box (cube, plane, quad)
        bool failed = false;  // no geometry, or nothing to build from
        std::shared_ptr<const sdf::MeshSdf> field;
        std::shared_ptr<struct Build> build;  // while a job makes it
        std::uint32_t offset = soft::kNoField, words = 0;
    };
    // The probes of one camera: what this frame writes and the frame before wrote, in turns.
    struct ProbeSet {
        int across = 0, down = 0, rays = 0;
        gpu::Buffer meta[2]{}, atlas[2]{}, ray{}, sh{}, past[2]{};  // past: the resolve's blocks of the frame before
        int width = 0, height = 0;
        gpu::View metaView[2]{}, atlasView[2]{}, rayView{}, shView{}, pastView[2]{};
        std::uint64_t bytes = 0;
        int last = 0;  // which of the pairs the frame before wrote
        std::uint64_t frame = 0, sceneKey = 0, originShifts = 0;
        bool filled = false;  // there is a frame before
        Mat4 view;
        float cam[4] = {};
        int settling = 0;          // frames until the light of a still view has filled in
        int hold = 0;              // frames the light's memory stays short after a change of what lights the world
        int held = 0;              // frames of them spent waiting for the lit points
        int slide = 0, slid = 0;   // the same after something moved, whose memory is cut less
        int vary = 0, varied = 0;  // ... and after a colour or an intensity varied, cut least
        bool raw = false;          // the frame before wrote no past blocks (a value for every pixel)
        std::uint64_t sky = 0;     // the sky and ambient light the history was gathered under (skyShown_)
    };
    struct CamImage {
        std::uint64_t key = 0, used = 0;
        gpu::Image image{};
        gpu::View storage{}, texture{};
        int width = 0, height = 0;
        ProbeSet probes;
    };

    // The entry of a mesh, brought up to date: a build launched, a finished one taken.
    Field& field_of(World& world, const MeshAsset& mesh, std::uint64_t frame, int& loads, bool hurry);
    // What stands for the drawn mesh: its own entry, or the flat mesh's while a displaced one has no field yet.
    Field& drawn_field(World& world, const MeshAsset& mesh, std::uint64_t frame, int& loads, bool hurry);
    void take(Field& f);
    void drop(Field& f);  // forgets the build in flight, keeping it until its job ends
    void add_meshes(const RenderScene& scene, const GpuRayScene* gpuScene, bool linear);
    void add_mesh(const SceneMesh& sm, Field& f, bool linear, std::vector<soft::Source>* kept = nullptr);
    // What the records of the GPU scene put in the world, and the key of what it was made of: a frame with the same key
    // puts it back without reading a record (at most soft::kMaxInstances sources).
    std::uint64_t record_key(const RenderScene& scene, const GpuRayScene& gpu, bool linear,
                             std::size_t cpuEmitters) const;
    struct Replay {
        std::uint64_t key = 0;  // 0: walk the records
        std::vector<soft::Source> sources;
        std::vector<soft::Light> emitters;
        int lost = 0;
    };
    Replay replay_;
    std::uint64_t walked_ = 0;
    DVec3 worldOrigin_{};
    void add_lights(World& world, bool linear);
    bool sample_emitter(const SceneMesh& sm, const soft::Source& s);
    bool make_shaders(Gpu& gpu);
    bool make_buffers(gpu::Device& device);
    void upload(gpu::CommandList& list);
    CamImage* image_of(const SoftFrame& f);
    void destroy(CamImage& img);
    void destroy(ProbeSet& set);
    bool make_probe_shaders(Gpu& gpu);
    bool make_probes(ProbeSet& set, int across, int down, int rays, int width, int height);

    struct Copy {  // of the staging buffer
        gpu::Buffer to;
        std::size_t at, from, size;
    };
    struct Terrain {
        std::uint64_t id = 0;
        soft::Ground ground;
    };

    std::vector<soft::Light> emitters_;  // of this frame's meshes ("gather" only)
    int emitterRoom_ = 0;
    std::unique_ptr<soft::ClipWorld> clip_;  // made by the first update_world: nothing is held while the setting is off
    std::vector<TerrainSampler> samplers_;
    std::vector<Terrain> terrains_;     // of this frame, for samplers_
    std::vector<soft::Light> sunless_;  // the local lights of this frame
    std::unordered_map<const MeshAsset*, Field> fields_;
    // Per mesh of the scene this frame, then per group of the GPU scene's records (null: not part of the world).
    std::vector<Field*> resolved_;
    std::vector<std::shared_ptr<struct Build>> orphans_;  // builds whose mesh is gone, until their jobs end
    std::vector<Copy> copies_;
    std::vector<float> packedLights_;
    bool exact_ = true, finish_ = false;
    int loading_ = 0;
    std::uint64_t skyKey_ = 0;    // of the ambient light and where the sky is: a change lights the fields' points again
    std::uint64_t skyShown_ = 0;  // skyKey_ and the bake in the atlas: a change restarts the probes' settling
    float skyPower_ = 0.0f;       // the sum of the sky's and the ambient light's colours when skyShown_ was made
    bool skyTile_ = false;        // ... and whether the sky came from the atlas
    bool skyBig_ = true;          // the last change of skyShown_ was a jump, not a drift
    bool gatherFailed_ = false, refuseProbes_ = false;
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
    gpu::Shader placeShader_{}, traceShader_{}, updateShader_{}, projectShader_{}, resolveShader_{};
    int probeState_ = 0;  // those five, as state_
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
