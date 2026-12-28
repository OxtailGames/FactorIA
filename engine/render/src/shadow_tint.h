// Shadows of what is not solid, without rays (M127.2): the transmittance maps of the translucent casters and the screen pass that
// writes from them the image the lit pass reads for the traced shadows (view depth, visibility and the colour that reaches each
// pixel from the sun and three local lights). shadow_tint.glsl has the programs; renderer_draw.cpp decides who casts and into
// which maps. docs/design/ARCHITECTURE_SHADOW_TINT.md.
#pragma once

#include <array>
#include <cstdint>
#include <span>
#include <vector>

#include "fa/core/math.h"
#include "gpu/device.h"
#include "mesh_batch.h"
#include "render_internal.h"
#include "render_scene.h"

namespace fa::render {

struct Frame;

inline constexpr int kTintLocalLights = 3;  // the slots of the lit pass's image (LightData::rtSlot 1 to 3)
inline constexpr int kTintMapWidth = 2048;  // of the image that holds the transmittance maps

// What a surface of a translucent caster does to the light that goes through it: the numbers of caster_fs_params.
struct TintTerms {
    float factor[4]{1.0f, 1.0f, 1.0f, 1.0f};
    float coef[4]{0.0f, 0.0f, 0.0f, 1.0f};
    float mode = 0.0f;  // 0 a sheet, 1 a volume, 2 a film
};

// Glass, as the shadow rays take it (rt_media.msli, rt_glass_shadow): the tint is base * transmission * (1 - metalness); a sheet
// (thickness 0) takes the tint and loses the reflection F0 at every surface; a volume takes the tint once, loses F0 at each face
// and absorbs the attenuation colour over the path inside it. `base` is in the scene's colour space.
TintTerms tint_glass_terms(const Color& base, const PartTransmission& t, float metalness);
// A blended surface that asks for a see-through shadow: it takes its share (the opacity) of the light and lets it through in its
// colour. base.a is the opacity.
TintTerms tint_film_terms(const Color& base);

// One shadow view of a tinted light and its tile in the maps' image.
struct TintView {
    int x = 0, y = 0, size = 0;  // texels, y from the top
    Mat4 viewProj;
    float light[4]{};  // caster_fs_params.light
};

// One instanced draw of translucent casters into one tile.
struct TintDraw {
    gpu::Buffer vertices{}, indices{};
    int vertexOffset = 0;  // byte offset of the part's first vertex in `vertices` (SubMesh::vertex_offset)
    int indexOffset = 0, indexCount = 0;
    int instanceOffset = 0, instances = 0;  // in ShadowTintPlan::instances, in bytes and instances
    int tintView = 0;                       // the index in ShadowTintPlan::views
    gpu::View texture{};                    // of a film; anything else: white
    TintTerms terms;
    float uvScale[2]{1.0f, 1.0f};
    int textureFix = 0;
    Vec3 centre;             // of the mesh's bounds, in its own space
    bool particles = false;  // the instances are particle records, six vertices each, no mesh
};

// What the screen pass needs besides the camera: screen_params.
struct TintScreen {
    float invViewProj[16]{};
    float eye[4]{};
    float fwd[4]{};
    float size[4]{};
    float sunDir[4]{};
    float split[4]{};
    float sunMat[4][16]{};
    float sunRect[4][4]{};
    float lightPos[kTintLocalLights][4]{};
    float lightMat[kTintLocalLights * 6][16]{};
    float lightRect[kTintLocalLights * 6][4]{};
};

// One part of a translucent caster, as the job gathered it (before the lights' views are known).
struct TintCaster {
    gpu::Buffer vertices{}, indices{};
    int vertexOffset = 0;  // as in TintDraw
    int indexOffset = 0, indexCount = 0;
    gpu::View texture{};
    TintTerms terms;
    float uvScale[2]{1.0f, 1.0f};
    int textureFix = 0;  // TextureAsset::tex_fix of the texture
    Mat4 model;
    std::uint32_t tint = 0;  // pack_instance_tint of the instance's tint
    Vec3 bmin, bmax;         // of the mesh, in its own space
    bool noCull = false;
    // A particle emitter's: one Mat4-sized record per particle (centre and half size; colour; uv rectangle; cos and sin of
    // its turn and the weight of its depth). Not empty: there is no mesh, `model` is the identity and the box is the world's.
    std::vector<Mat4> quads;
};

struct ShadowTintPlan {
    bool on = false;            // this job writes the image
    bool sun = false;           // the sun's colour is in it
    int locals = 0;             // local lights in it (their LightData::rtSlot is 1 to locals)
    int width = 0, height = 0;  // of the maps' image
    std::vector<TintView> views;
    std::vector<TintDraw> draws;
    std::vector<Mat4> instanceData;  // of the draws, uploaded into `instances`
    gpu::Buffer instances{};
    TintScreen screen;
    std::array<int, kTintLocalLights> localLight{-1, -1, -1};  // index in the frame's light table
};

// The parts of `item` whose shadow is coloured (bit p: part p, the first 64), each added to `out`: glass as the shadow rays take
// it, and the blended parts of a MeshRenderer with translucentShadow. 0: the item casts as ever. `linear`: the scene's colours are.
std::uint64_t gather_tint_casters(const MeshItem& item, bool linear, TextureAsset* white, std::vector<TintCaster>& out);

// The particles of the emitters with castShadow that `frame`'s camera shows, one caster per emitter (and per sub-emitter),
// appended to `out`. An emitter with more than kTintParticleQuads live particles is drawn with every n-th of them, each
// n times as dense, and all of them share kTintParticleFrame.
void gather_tint_particles(World& world, Frame& frame, std::vector<TintCaster>& out);
inline constexpr int kTintParticleQuads = 4096;
inline constexpr int kTintParticleFrame = 32768;
// Every how many of its `live` (> 0) particles an emitter draws one, when all of the frame's ask for `asked` records together.
int tint_particle_step(int live, long long asked);
// A map that only particles are in is drawn with at most this many texels a side (half for a point or spot light's).
inline constexpr int kTintParticleTile = 512;

// A local light that may be tinted.
struct TintLight {
    int light = 0;             // its index in the frame's light table
    Vec3 position, direction;  // direction: a spot's axis
    float range = 1.0f;
    float spotAngle = 0.0f;  // degrees, of a spot
    bool cube = true;        // a point or area light: six views
    float importance = 0.0f;
};

struct TintViewsIn {
    Mat4 invViewProj;  // of the camera the prepass is drawn with
    Vec3 eye, forward;
    bool zeroToOne = true, isGl = false;
    int width = 0, height = 0;            // of the prepass
    int sunCascades = 0;                  // 0: the sun casts no shadow
    const Mat4* sunViewProj = nullptr;    // [sunCascades]
    const float* sunSplits = nullptr;     // [sunCascades]
    Vec3 sunDirection;                    // toward the sun
    int sunTile = 1024, localTile = 512;  // texels per side of a map
    std::vector<TintLight> lights;        // those with a shadow
};

// Picks the views and the (at most three) local lights whose casters are coloured, places the maps' tiles and writes the draws and
// the screen pass's numbers. plan.on false: no caster is in any light's view.
void plan_tint_views(ShadowTintPlan& plan, const TintViewsIn& in, const std::vector<TintCaster>& casters);

// Places the tiles of `views` (size already set) in an image kTintMapWidth wide, in order; returns its height.
int place_tint_tiles(std::vector<TintView>& views);

class ShadowTint {
public:
    // True when the programs and pipelines exist (made on the first call). False: the device cannot (warned once), and the
    // translucent casters stay solid.
    bool ready(gpu::Device& device);
    void release();
    static TargetFormat maps_format() { return TargetFormat{gpu::PixelFormat::Rgba16F, gpu::PixelFormat::None, 1}; }
    static TargetFormat screen_format() { return TargetFormat{gpu::PixelFormat::Rgba32F, gpu::PixelFormat::None, 1}; }
    // Draws the casters of the plan into the maps (a pass cleared to 0).
    void draw_maps(gpu::CommandList& list, const ShadowTintPlan& plan, gpu::Sampler sampler, int& drawCalls);
    // Writes the image (twice as wide as the prepass).
    void draw_screen(gpu::CommandList& list, const ShadowTintPlan& plan, gpu::Buffer triangle, gpu::View prepass,
                     gpu::View maps, gpu::Sampler nearest, int& drawCalls);

private:
    int state_ = 0;  // 0 not tried, 1 ready, -1 failed
    gpu::Device* device_ = nullptr;
    gpu::Shader casterShader_{}, particleShader_{}, screenShader_{};
    gpu::Pipeline caster_{}, particle_{}, screen_{};
};

}  // namespace fa::render
