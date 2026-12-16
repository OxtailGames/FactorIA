#include "renderer_shells.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <utility>

#include "color_space.h"
#include "fa/core/log.h"
#include "fa/scene/shells.h"
#include "fa/scene/wind.h"
#include "fa/scene/world.h"
#include "gpu/sokol_shaders.h"
#include "shader_cache.h"
#include "shaders/shells.glsl.h"

namespace fa::render {

namespace {

// The slots a built-in program declares (as Gpu's program_slots).
MaterialProgram program_slots(gpu::Shader shader, const gpu::ShaderDesc& desc) {
    MaterialProgram out;
    out.shader = shader;
    for (int i = 0; i < gpu::kMaxUniformBlocks; ++i) {
        if (desc.uniformBlocks[i].stage == gpu::ShaderStage::None) continue;
        out.ubMask |= 1u << i;
        out.ubSize[i] = desc.uniformBlocks[i].size;
    }
    for (int i = 0; i < gpu::kMaxViews; ++i)
        if (desc.views[i].texture.stage != gpu::ShaderStage::None) out.viewMask |= 1u << i;
    for (int i = 0; i < gpu::kMaxSamplers; ++i)
        if (desc.samplers[i].stage != gpu::ShaderStage::None) out.samplerMask |= 1u << i;
    return out;
}

// The tip of a strand leans at most this share of the height in the scene's wind (shaders/shells.glsl: 0.02 m per m/s, capped at it), and the swing
// and the flutter of the top level add up to this share of (the lean + the breeze) beyond it: the shader's 0.35 of the swing and 0.1 of the
// flutter reach about 0.54 of it in the worst phase, so 0.55 keeps the culling box around the strands of every phase.
constexpr float kWindLeanMaxShare = 0.6f;
constexpr float kWindSwingShare = 0.55f;

float finite_in(float v, float lo, float hi, float fallback) {
    return std::isfinite(v) ? std::clamp(v, lo, hi) : fallback;
}

// The five vec4 of the draw's block (shaders/shells.glsl), as the values of the material's params.
struct Block {
    float v[5][4]{};
};

std::size_t hash_block(const Block& b) {
    std::uint64_t h = 0x9e3779b97f4a7c15ull;
    for (const auto& row : b.v)
        for (float f : row) {
            std::uint32_t bits;
            std::memcpy(&bits, &f, sizeof(bits));
            h ^= bits + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
        }
    return std::size_t(h ? h : 1);
}

}  // namespace

void ShellsRenderer::destroy() {
    entries_.clear();
    material_.reset();
    for (gpu::Shader& s : shaders_) {
        if (s.id && device_) device_->destroy_shader(s);
        s = {};
    }
    matState_ = 0;
    lastLayers_ = 0;
    capWarned_ = false;
    pruned_ = ~std::uint64_t(0);
    device_ = nullptr;
}

// The in-memory material the layers are drawn with: the three programs of shaders/shells.glsl and five vec4 of draw params. alphaMode "clip"
// makes the engine run surface() in the shadow and prepass programs too (the strands are cut-outs there as well). null when the GPU rejects the
// shaders (said once).
MaterialAsset* ShellsRenderer::material(gpu::Device& device) {
    if (matState_ != 0) return matState_ > 0 ? material_.get() : nullptr;
    device_ = &device;
    // In the order of kProgMesh .. kProgPrepassSkin: the plain program and its skinned twin of the colour, the shadow and the prepass passes.
    const gpu::ShaderDesc descs[6] = {gpu::generated_shader_desc(device, shells_shells_shader_desc),
                                      gpu::generated_shader_desc(device, shells_shells_skin_shader_desc),
                                      gpu::generated_shader_desc(device, shells_shadow_shader_desc),
                                      gpu::generated_shader_desc(device, shells_shadow_skin_shader_desc),
                                      gpu::generated_shader_desc(device, shells_prepass_shader_desc),
                                      gpu::generated_shader_desc(device, shells_prepass_skin_shader_desc)};
    const char* labels[6] = {"shells_shells",      "shells_shells_skin", "shells_shadow",
                             "shells_shadow_skin", "shells_prepass",     "shells_prepass_skin"};
    static_assert(kProgMesh + 1 == kProgMeshSkin && kProgShadow + 1 == kProgShadowSkin &&
                  kProgPrepass + 1 == kProgPrepassSkin);
    bool ok = true;
    for (int i = 0; i < 6; ++i) {
        shaders_[i] = make_shader(device, descs[i], labels[i]);
        ok = ok && shaders_[i].id && device.state(shaders_[i]) == gpu::ResourceState::Valid;
    }
    if (!ok) {
        for (gpu::Shader& s : shaders_) {
            if (s.id) device.destroy_shader(s);
            s = {};
        }
        matState_ = -1;
        FA_ERROR("render",
                 "The Shells program could not be built for this graphics backend (see the sokol log lines above), so "
                 "Shells draws nothing and the meshes keep their own surface. Hint: update the graphics driver (Mesa: "
                 "try LIBGL_ALWAYS_SOFTWARE=1).");
        return nullptr;
    }
    auto m = std::make_unique<MaterialAsset>();
    m->path = "<shells>";
    m->kind = MaterialKind::Mesh;
    m->lighting = "pbr";
    m->alphaMode = "clip";
    m->doubleSided = false;
    m->instanceVec4 = 1;
    for (const char* name : {"rootHeight", "tipThickness", "gravityDensity", "shape", "lean"}) {
        MaterialParamDef p;
        p.name = name;
        p.components = 4;
        m->params.push_back(std::move(p));
    }
    m->programs[kProgMesh] = program_slots(shaders_[0], descs[0]);
    m->programs[kProgMeshSkin] = program_slots(shaders_[1], descs[1]);
    m->programs[kProgShadow] = program_slots(shaders_[2], descs[2]);
    m->programs[kProgShadowSkin] = program_slots(shaders_[3], descs[3]);
    m->programs[kProgPrepass] = program_slots(shaders_[4], descs[4]);
    m->programs[kProgPrepassSkin] = program_slots(shaders_[5], descs[5]);
    m->generation = 1;
    m->ok = true;
    material_ = std::move(m);
    matState_ = 1;
    return material_.get();
}

ShellsRenderer::Counts ShellsRenderer::gather(const View& view, std::vector<MeshItem>& meshes,
                                              std::vector<char>& blended) {
    Counts counts;
    lastLayers_ = 0;
    if (!view.world) return counts;
    World& world = *view.world;
    if (pruned_ != view.serial) {  // once a frame: what no camera asked for in the last few frames is forgotten
        pruned_ = view.serial;
        for (auto it = entries_.begin(); it != entries_.end();) {
            if (view.serial > it->second->seen + 3)
                it = entries_.erase(it);
            else
                ++it;
        }
    }
    // vegetationQuality off: no layers at all (the entities keep their own mesh).
    if (!world.any<Shells>() || !view.device || view.vegetation == VegetationQuality::Off) return counts;
    MaterialAsset* mat = material(*view.device);
    if (!mat) return counts;

    // The wind level the shader works at: 1 = the whole coat leans (vegetationQuality cheap), 2 = also the swing and the flutter of the tips.
    const float windLevel = view.vegetation == VegetationQuality::Full ? 2.0f : 1.0f;
    const bool windy = !scene_wind_field(world.settings(), view.time).calm();
    const std::size_t n0 = meshes.size();
    std::vector<MeshItem> made;
    int budget = kShellsMaxItems;
    for (std::size_t i = 0; i < n0; ++i) {
        const MeshItem& base = meshes[i];
        if (blended[i] || !base.mesh || !base.mr || base.entity.is_null()) continue;
        if (base.foliage || base.terrain || base.impostor || base.water || base.lm.mesh || base.lodFade < 0.0f)
            continue;
        const Shells* sh = world.get<Shells>(base.entity);
        if (!sh) continue;
        std::unique_ptr<Entry>& slot = entries_[{view.world, base.entity.bits()}];
        if (!slot) slot = std::make_unique<Entry>();
        Entry& en = *slot;
        en.seen = view.serial;
        if (base.morph) {  // a part that blends morph targets: the layers would stay in the base shape
            if (!en.morphWarned) {
                en.morphWarned = true;
                FA_WARN("render",
                        "Shells on '{}' draws no layers: the mesh blends morph targets, and Shells works on static and "
                        "skinned meshes only (the mesh itself is drawn as ever). Hint: use Shells on a MeshRenderer "
                        "with no MorphWeights, or set every weight to 0.",
                        world.id_of(base.entity));
            }
            continue;
        }
        const int n = shells_layers_at(*sh, base.dist, view.layerScale);
        if (n <= 0) continue;
        if (n > budget) {
            if (!capWarned_) {
                capWarned_ = true;
                FA_WARN("render",
                        "Shells: more than {} layer items in one view, so the entities after '{}' get no layers this "
                        "frame. Hint: lower Shells.layers, or shorten lodDistance and fadeEnd, so fewer fur patches "
                        "are drawn in layers at once.",
                        kShellsMaxItems, world.id_of(base.entity));
            }
            break;
        }
        const Mat4& model = base.model;
        const float sc = std::min({length(Vec3{model.at(0, 0), model.at(0, 1), model.at(0, 2)}),
                                   length(Vec3{model.at(1, 0), model.at(1, 1), model.at(1, 2)}),
                                   length(Vec3{model.at(2, 0), model.at(2, 1), model.at(2, 2)})});
        if (!(sc > 1e-6f) || !std::isfinite(sc)) continue;

        // The values of the draw, sanitised (a script may have set anything).
        const float height = finite_in(sh->height, 0.001f, 2.0f, 0.05f);
        const Vec3 gravity{finite_in(sh->gravity.x, -10.0f, 10.0f, 0.0f), finite_in(sh->gravity.y, -10.0f, 10.0f, 0.0f),
                           finite_in(sh->gravity.z, -10.0f, 10.0f, 0.0f)};
        const float curl = finite_in(sh->curl, 0.0f, 1.0f, 0.0f);
        const float breeze = finite_in(sh->windStrength, 0.0f, 2.0f, 0.0f);
        const float sceneWind = finite_in(sh->sceneWind, 0.0f, 4.0f, 0.0f);
        // The scene's wind is read on the GPU (shaders/shells.glsl: the same gusts as the plants), so the block holds only how much of it counts and the
        // level; the layers of an entity stay one batch while nothing about the component changes.
        const float windLean = windy ? sceneWind : 0.0f;
        const Color root = to_scene(sh->rootColor, view.linear);
        const Color tip = to_scene(sh->tipColor, view.linear);
        Block b;
        const float rows[5][4] = {{root.r, root.g, root.b, height},
                                  {tip.r, tip.g, tip.b, finite_in(sh->thickness, 0.05f, 1.0f, 0.6f)},
                                  {gravity.x, gravity.y, gravity.z, finite_in(sh->density, 1.0f, 4000.0f, 120.0f)},
                                  {float(sh->noise % 65536), curl, breeze, 0.0f},
                                  {sceneWind, windLevel, 0.0f, 0.0f}};
        std::memcpy(b.v, rows, sizeof(rows));

        // Where the raised strands can reach, in model space, to cull with.
        const float leanBound = windLean > 0.0f ? kWindLeanMaxShare * height : 0.0f;
        const float swing = windLevel > 1.5f ? kWindSwingShare * (leanBound + breeze) : 0.0f;
        const float reach = height + length(gravity) + breeze * 1.5f + leanBound + swing + curl * height * 0.35f;
        const float grow = reach / sc;
        const Vec3 lo = base.bmin - Vec3{grow, grow, grow};
        const Vec3 hi = base.bmax + Vec3{grow, grow, grow};
        bool visible = base.visible;
        // Not in the picture: out of the view, or hidden by an occluder (its own box is in the view then). Only the first can show strands.
        if (!visible && !box_in_frustum(view.viewProj, view.z01, base.bmin, base.bmax, model))
            visible = box_in_frustum(view.viewProj, view.z01, lo, hi, model);
        if (!visible && !sh->castShadows) continue;

        if (en.copiedAt !=
            view.serial) {  // the copy of the MeshRenderer the layers point at: once a frame, whichever camera asks first
            en.copiedAt = view.serial;
            en.mr = *base.mr;
            en.mr.castShadows = sh->castShadows && base.mr->castShadows;
            Json p = Json::object();
            const char* names[5] = {"rootHeight", "tipThickness", "gravityDensity", "shape", "lean"};
            for (int r = 0; r < 5; ++r) p[names[r]] = Json::array({b.v[r][0], b.v[r][1], b.v[r][2], b.v[r][3]});
            en.params = std::move(p);
            en.mr.materialParams = en.params;
            en.paramsHash = hash_block(b);
        }
        MeshItem it = base;
        it.mr = &en.mr;
        it.material = mat;
        it.shell = true;
        it.keyed = true;
        it.sortKey = kShellsSortKey;
        it.lodFade = 0.0f;
        it.paramsHash = en.paramsHash;
        it.visible = visible;
        it.casts = false;
        it.bmin = lo;
        it.bmax = hi;
        const Vec3 origin = model.transform_point({0, 0, 0});  // where the gusts of the wind are read
        it.terrainNode = {};
        it.terrainNode[1] = origin.x;
        it.terrainNode[2] = origin.y;
        it.terrainNode[3] = origin.z;
        for (int k = 0; k < n; ++k) {
            it.terrainNode[0] = float(k + 1) / float(n);
            made.push_back(it);
        }
        budget -= n;
        ++counts.entities;
        counts.layers += n;
    }
    meshes.reserve(meshes.size() + made.size());
    blended.reserve(blended.size() + made.size());
    for (MeshItem& m : made) {
        meshes.push_back(std::move(m));
        blended.push_back(0);
    }
    lastLayers_ = counts.layers;
    return counts;
}

}  // namespace fa::render
