// Screen-space global illumination (PostProcess.ssgi*): one diffuse bounce of light taken from what the camera shows. It works on the lit colour
// of this frame's opaque pass, between it and the rest of the main pass (so before the ambient occlusion, the fog and anything blended), and
// reads the prepass of its camera (depth and normals), the thin G-buffer (albedo, metalness) and the velocity image. The passes of one camera,
// all full-screen triangles (shaders/ssgi.glsl):
//
//   ssgi-levels-1/-2 depth, normal and colour at half and at a quarter of the camera's resolution, for the far steps of the march
//   ssgi-trace       the march over the depth image, at half the camera's resolution (full for the ultra quality)
//   ssgi-temporal    accumulation over frames into the camera's history
//   ssgi-blur-h/-v   edge-aware blur
//   ssgi-upsample    the change of the picture, at the camera's resolution
//
// and one draw inside the main pass (draw_apply) that adds it (two on an 8-bit target: one adds, one subtracts). A frame without the effect declares no pass, makes no image and
// builds no shader. Each camera (and each eye of a headset) keeps its own history; a capture that renders outside the game's frames reads it
// and leaves it alone.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <tuple>
#include <vector>

#include "frame_graph.h"
#include "postprocess.h"
#include "render_internal.h"
#include "renderer_ssao.h"
#include "transient_targets.h"

namespace fa::render {

// The ambient light the pass takes out where surfaces cover it, and the scene's fog that weighs what it adds and takes, filled by the main
// pass once the sky's bake is known (the same uniforms the lit shader reads).
struct SsgiAmbient {
    float color[3] = {0.0f, 0.0f, 0.0f};  // the constant ambient light
    float flash = 1.0f;                   // the gain of a lightning flash
    float fog[4] = {};                    // density (0: none), linear start and end, 1 = linear
    gpu::View atlas{};                    // the probe atlas when `sky` is set
    float atlasSize = 1.0f;
    float skyTileX = 0.0f, skyTileY = 0.0f;
    std::uint64_t skyBake = 0;  // which bake of the sky the atlas holds: it can change with the tile in place
    bool rgba8 = false;
    bool sky = false;  // the sky's spherical harmonics replace the constant
    bool occluded =
        false;  // the screen-space ambient occlusion darkens this camera: the covered ambient light is its job
};

// What the passes of one camera need, on top of the settings.
struct SsgiFrame {
    SsaoCamera camera;
    Mat4 view;                    // world -> view of this frame
    PrepassRef prepass;           // depth and normals, the size of the camera's rectangle
    PrepassRef velocity;          // invalid: the camera's own motion alone
    PrepassRef albedo, material;  // the thin G-buffer
    ResourceId game;              // the picture, with the opaque geometry drawn
    gpu::View scene{};            // its texture view
    PostRect rect;                // the camera's rectangle of the picture
    int picW = 0, picH = 0;
    std::uint64_t camKey = 0, serial = 0, sceneKey = 0, originShifts = 0;
    bool prevValid = false;                // false: a cut; the history is not read
    bool keep = false;                     // a frame of the game: the history moves on; else it is only read
    const SsgiAmbient* ambient = nullptr;  // read when the passes execute; must outlive the graph
};

// What the main pass draws once the passes are declared.
struct SsgiApply {
    bool valid = false;
    ResourceId delta;
    const TransientTargets* targets = nullptr;
    int w = 0, h = 0;
};

class Ssgi {
public:
    enum class Prog { Levels, Trace, Temporal, Blur, Upsample, ApplyAdd, ApplySubtract, Count };

    Ssgi() = default;
    Ssgi(const Ssgi&) = delete;
    Ssgi& operator=(const Ssgi&) = delete;

    // Declares the passes of one camera; `out` says what the main pass applies. Returns the number of passes declared (0: nothing is drawn:
    // no effect, an input is missing, or shaders or images the GPU cannot make; logged once). `before` is called once, just before the
    // first pass is declared and only then: the caller declares there the pass that draws what the trace reads.
    int add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, const SsgiSettings& s, const SsgiFrame& f,
                   int* drawCalls, const std::string& job, SsgiApply* out, const std::function<void()>& before);
    // Inside the main pass, over the camera's viewport: adds the change (on an 8-bit target its positive part, then subtracts the rest).
    void draw_apply(gpu::CommandList& list, Gpu& gpu, const SsgiApply& apply, gpu::View delta, float glFlip,
                    const TargetFormat& format, int* drawCalls);

    // Frees the histories of the cameras that drew nothing for a frame.
    void sweep(std::uint64_t serial);
    // Destroys the shaders, the pipelines and the histories; call while the graphics context is open.
    void release();
    // Forgets the histories and the images the GPU refused (the game target was resized or recreated). With `stepOnly` (a step of the
    // dynamic resolution) the histories stay: they are read by uv, so the next frame carries them over to the new size.
    void forget_targets(bool stepOnly = false);

    // How many times a history could not be used (a cut, a new size or scene, an origin shift, a gap): for tests.
    int resets() const { return resets_; }
    std::size_t histories() const { return slots_.size(); }
    // The memory the histories take now.
    std::uint64_t history_bytes() const;
    // For tests: the GPU refuses every new history image; how many images of a history were asked of it since the renderer was made.
    void set_refuse(bool refuse) { refuse_ = refuse; }
    int attempts() const { return attempts_; }

private:
    struct Slot {
        int w = 0, h = 0, fullW = 0, fullH = 0;
        Target color[2], meta[2];  // a side keeps the size it was made at until it is written again
        int last = -1;
        int lastFullW = 0, lastFullH = 0,
            lastScale = 1;      // of side `last`: the prepass it was made from, and its pixels per texel
        bool resample = false;  // the next size is a step of the dynamic resolution: keep the history
        std::uint64_t serial = 0, planned = 0, sceneKey = 0, originShifts = 0, frames = 0;
        Mat4 view;
        SsaoCamera camera;
    };
    struct PipelineEntry {
        Prog prog;
        TargetFormat format;
        gpu::Pipeline pipeline;
    };

    bool ready(Gpu& gpu);
    gpu::Pipeline pipeline(Prog prog, const TargetFormat& format);
    std::shared_ptr<Slot> slot_for(std::uint64_t key, std::uint64_t sceneKey, int w, int h, int fullW, int fullH,
                                   bool keep, const std::string& job);
    bool side_valid(const Slot& slot, int side) const;
    void destroy_side(Slot& slot, int side);
    void destroy(Slot& slot);

    gpu::Device* device_ = nullptr;
    gpu::Shader shaders_[6]{};
    std::vector<PipelineEntry> pipelines_;
    std::map<std::uint64_t, std::shared_ptr<Slot>> slots_;
    // Scene, camera and size: another scene asks again, the GPU may have the memory by then.
    std::set<std::tuple<std::uint64_t, std::uint64_t, int, int>>
        refused_;  // the scene, camera and size of the histories the GPU would not make
    bool refuse_ = false;
    int attempts_ = 0;
    int state_ = 0;  // 0 = shaders not made yet, 1 = ready, -1 = failed (logged)
    bool warned_ = false;
    int resets_ = 0;
};

}  // namespace fa::render
