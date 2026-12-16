// The underwater view (M109-W2c): what a perspective 3D camera sees when it is under a Water, or when the waterline crosses its screen. The
// engine draws it on its own whenever a camera is in the water (a game needs no PostProcess for it); PostProcess.underwaterEnabled = false
// turns it off for a camera that has a PostProcess, and underwaterDistortion tunes the wobble. Two parts:
//
//   detect_underwater   (CPU, every frame, every camera that draws the 3D world)
//       Asks water_sample_at (the query of water.sample and of the buoyancy) for the surface that covers the camera's point, waves included, so
//       the shape of the Water (plane, mesh, river, ocean) and its limits count as they do for everything else. The camera is UNDER when it is
//       deeper than the near plane's reach (the farthest corner of the near plane from the eye), CROSSING when it is within that reach of the
//       surface, either side (the near plane dips through it: the waterline crosses the screen), and NONE otherwise: nothing is declared.
//   Underwater          (two passes per camera, renderer_ssr.h's layout)
//       underwater-fx    picture + prepass -> a scratch image of the camera's size: the picture seen through the water (shaders/underwater.glsl)
//       underwater-copy  the scratch -> the camera's rectangle of the picture
//       They run after the sun shafts and before the temporal antialiasing, on the scene colour, so the exposure, the bloom and the rest of the
//       stack see the underwater picture. The screen-space items (the HUD) are never put through them.
//
// A frame in which no camera is in the water declares no pass, makes no image and builds no shader; the only cost is one water_sample_at per
// camera, and not even that without a Water in the scene. Orthographic cameras are not drawn (the view needs the rays of a perspective one). The
// prepass is asked for by the camera that is in the water (renderer_draw.cpp, plan_job), as a Water's own depth effects do.
//
// Underwater owns its shaders and pipelines (created on first use, destroyed by release()). The plan is pure CPU and needs no GPU.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/camera_geometry.h"
#include "fa/scene/postprocess.h"
#include "fa/scene/water.h"
#include "fa/scene/world.h"

#include "bloom.h"
#include "frame_graph.h"
#include "render_internal.h"
#include "transient_targets.h"

namespace fa::render {

struct PostStack;
struct PostRect;
struct PrepassRef;

enum class UnderwaterMode : std::uint8_t {
    None,  // the camera is out of the water, farther from its surface than the near plane reaches (or no water covers it)
    Under,  // the whole near plane is under the surface
    Crossing,  // the surface crosses the near plane: only the pixels whose view ray starts under it are drawn, with a soft edge
};

// Where a camera is relative to the water that covers its point.
struct UnderwaterView {
    UnderwaterMode mode = UnderwaterMode::None;
    Entity water = kNullEntity;  // the Water the query found (the one the camera is in, or the nearest one below it)
    float surface = 0.0f;        // the world y (local space) of its surface at the camera's x and z, waves included
    float depth = 0.0f;          // metres the camera is below that surface (negative above it)
    float reach = 0.0f;          // metres: how far from the eye the farthest point of the near plane is
};

// The distance from the eye to the farthest corner of the near plane of a perspective camera (+ 5%): the camera whose surface is farther than
// that is not crossed by it. A camera whose matrix cannot be used gets twice the near plane.
float underwater_reach(const CameraGeometry& cam);

// The mode of `cam` in `world`. `cache`: the WaterCache of the caller (null: water_sample_at's own); one per renderer, it keeps the splines' curves.
// None for an orthographic camera, a world without a Water, a camera outside every Water's limits and a position that is not finite.
UnderwaterView detect_underwater(const World& world, const CameraGeometry& cam, WaterCache* cache);

// What a camera's passes draw: the water's look and the camera's geometry, clamped. Empty (any() false) when the camera is not in the water or
// there is nothing to draw (no fog, no absorption and no wobble).
struct UnderwaterPlan {
    UnderwaterMode mode = UnderwaterMode::None;
    float surface = 0.0f;    // world y of the surface at the camera
    float depth = 0.0f;      // metres below the surface (negative above)
    float color[3]{};        // underwaterColor in the scene's colour space
    float density = 0.0f;    // underwaterFogDensity, 0 .. 5 per metre
    float absorption[3]{};   // Water.absorption, 0 .. 100 per metre
    float lightK = 0.0f;     // per metre of depth: how fast the light that comes down from the surface thins
    float wobble = 0.0f;     // the amplitude of the wobble, as a fraction of the picture
    float time = 0.0f;       // World::time() wrapped to 64 s, as 0 .. 1
    float nearPlane = 0.1f;  // view depth
    float proj[8]{};         // P00, P11, P02, P12, P03, P13, P32, P33 (shaders/underwater.glsl)
    float eye[3]{};          // the camera's position (local space)
    float axisY[3]{};        // the y components of the camera's right, up and forward
    bool any() const { return mode != UnderwaterMode::None; }
};

// The plan of a camera. `stack`: its PostProcess stack (null: none, the camera sees the view); a stack without the underwater effect
// (PostProcess.underwaterEnabled false) gives an empty plan, and one with it scales the wobble by its underwaterDistortion. `linear`: the scene's colours are linear light. `allowed`: false when the quality turns the depth effects of the water off.
UnderwaterPlan make_underwater_plan(const World& world, const CameraGeometry& cam, const PostStack* stack, bool linear,
                                    bool allowed, WaterCache* cache);

class Underwater {
public:
    Underwater() = default;
    Underwater(const Underwater&) = delete;
    Underwater& operator=(const Underwater&) = delete;

    // Declares the passes of one camera in `graph`: after the passes that draw `game` (the imported resource of the picture, texture view
    // `srcTex`), as Ssr::add_passes (bloom.h's BloomTarget `dst`). Each pass adds one to *drawCalls when it runs. Returns the number of
    // passes declared (0: nothing is drawn: no plan, no prepass, shaders or targets the GPU cannot make; logged once).
    int add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, const UnderwaterPlan& plan,
                   const PostRect& rect, int picW, int picH, ResourceId game, gpu::View srcTex, const BloomTarget& dst,
                   const PrepassRef& prepass, int* drawCalls, const std::string& job);

    // Destroys the shaders and the pipelines; call while the graphics context is open.
    void release();
    // Forgets that creating the scratch image failed (the game target was resized or recreated).
    void forget_targets();

    enum class Prog { Fx, Copy, Count };
    bool ready(Gpu& gpu);
    gpu::Pipeline pipeline(Prog prog, const TargetFormat& format);

private:
    struct PipelineEntry {
        Prog prog;
        TargetFormat format;
        gpu::Pipeline pipeline;
    };
    gpu::Device* device_ =
        nullptr;  // the device of the first ready(): the shaders and pipelines are made and destroyed on it
    gpu::Shader shaders_[int(Prog::Count)]{};
    std::vector<PipelineEntry> pipelines_;
    int state_ = 0;  // 0 = shaders not made yet, 1 = ready, -1 = failed (logged)
    bool warnedTargets_ = false;
    std::vector<std::uint64_t> failed_;  // shapes whose scratch image could not be made (not tried again every frame)
    std::vector<std::uint64_t>
        probed_;  // shapes whose scratch image was made once (the GPU can have it): not probed every frame
};

}  // namespace fa::render
