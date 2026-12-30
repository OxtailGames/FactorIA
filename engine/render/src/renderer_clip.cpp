#include "renderer_clip.h"

#include "fa/core/log.h"
#include "gpu/sokol_shaders.h"
#include "shader_cache.h"
#include "shaders/mesh_clip.glsl.h"
#include "shaders/mesh_clip_wind.glsl.h"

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

// The morph variants keep the attribute locations of the programs they vary, so the custom pipelines' vertex layout serves both.
static_assert(ATTR_mesh_clip_mesh_morph_fa_inst_m0 == ATTR_mesh_clip_mesh_fa_inst_m0,
              "mesh_morph.glsl's vertex stages declare the attributes of the ones they vary");
static_assert(ATTR_mesh_clip_mesh_skin_morph_fa_joints == ATTR_mesh_clip_mesh_skin_fa_joints,
              "mesh_morph.glsl's vertex stages declare the attributes of the ones they vary");
static_assert(ATTR_mesh_clip_shadow_morph_fa_texcoord0 == ATTR_mesh_clip_shadow_fa_texcoord0,
              "mesh_morph.glsl's vertex stages declare the attributes of the ones they vary");
static_assert(ATTR_mesh_clip_shadow_skin_morph_fa_color == ATTR_mesh_clip_shadow_skin_fa_color,
              "mesh_morph.glsl's vertex stages declare the attributes of the ones they vary");
static_assert(ATTR_mesh_clip_prepass_morph_fa_prev_r0 == ATTR_mesh_clip_prepass_fa_prev_r0,
              "mesh_morph.glsl's vertex stages declare the attributes of the ones they vary");
static_assert(ATTR_mesh_clip_prepass_skin_morph_fa_prev_r0 == ATTR_mesh_clip_prepass_skin_fa_prev_r0,
              "mesh_morph.glsl's vertex stages declare the attributes of the ones they vary");

// The wind stages keep the locations of the programs they vary, and read the channel where a material's uv1 goes (the pipelines of the
// wind material are those of a material with uv1).
static_assert(ATTR_mesh_clip_wind_mesh_fa_inst_m0 == ATTR_mesh_clip_mesh_fa_inst_m0,
              "vs has the attributes of the clip vs");
static_assert(ATTR_mesh_clip_wind_shadow_fa_texcoord0 == ATTR_mesh_clip_shadow_fa_texcoord0,
              "shadow_vs_clip_wind has the attributes of shadow_vs");
static_assert(ATTR_mesh_clip_wind_mesh_fa_attr_uv1 == kExtraAttrBase &&
                  ATTR_mesh_clip_wind_shadow_fa_attr_uv1 == kExtraAttrBase &&
                  ATTR_mesh_clip_wind_prepass_fa_attr_uv1 == kExtraAttrBase,
              "the wind channel is the first extra attribute");
static_assert(ATTR_mesh_clip_wind_prepass_fa_prev_r0 == kExtraAttrBase + 1,
              "the previous model follows the wind channel");

// An in-memory material of the engine's cut-outs, without programs yet.
std::unique_ptr<MaterialAsset> clip_asset(const char* path) {
    auto m = std::make_unique<MaterialAsset>();
    m->path = path;
    m->kind = MaterialKind::Mesh;
    m->lighting = "pbr";
    m->alphaMode = "clip";
    m->doubleSided = false;  // the part's own doubleSided decides
    m->generation = 1;
    m->ok = true;
    return m;
}

}  // namespace

gpu::ShaderDesc ClipMaterial::fragment_desc(const gpu::Device& device, ClusterProgram which) {
    return gpu::generated_shader_desc(device, which == ClusterProgram::MainClip     ? mesh_clip_mesh_shader_desc
                                              : which == ClusterProgram::ShadowClip ? mesh_clip_shadow_shader_desc
                                                                                    : mesh_clip_prepass_shader_desc);
}

MaterialAsset* ClipMaterial::get(gpu::Device& device) {
    if (state_ != 0) return state_ > 0 ? material_.get() : nullptr;
    device_ = &device;
    const gpu::ShaderDesc descs[6] = {gpu::generated_shader_desc(device, mesh_clip_mesh_shader_desc),
                                      gpu::generated_shader_desc(device, mesh_clip_mesh_skin_shader_desc),
                                      gpu::generated_shader_desc(device, mesh_clip_shadow_shader_desc),
                                      gpu::generated_shader_desc(device, mesh_clip_shadow_skin_shader_desc),
                                      gpu::generated_shader_desc(device, mesh_clip_prepass_shader_desc),
                                      gpu::generated_shader_desc(device, mesh_clip_prepass_skin_shader_desc)};
    const char* labels[6] = {"mesh_clip_mesh",        "mesh_clip_mesh_skin", "mesh_clip_shadow",
                             "mesh_clip_shadow_skin", "mesh_clip_prepass",   "mesh_clip_prepass_skin"};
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
        state_ = -1;
        FA_ERROR(
            "render",
            "The program of the materials with alphaMode \"clip\" could not be built for this graphics backend (see "
            "the "
            "sokol log lines above), so those materials are drawn opaque, without their cut-out holes. Hint: update "
            "the graphics driver (Mesa: try LIBGL_ALWAYS_SOFTWARE=1).");
        return nullptr;
    }
    auto m = clip_asset("<clip>");
    m->programs[kProgMesh] = program_slots(shaders_[0], descs[0]);
    m->programs[kProgMeshSkin] = program_slots(shaders_[1], descs[1]);
    m->programs[kProgShadow] = program_slots(shaders_[2], descs[2]);
    m->programs[kProgShadowSkin] = program_slots(shaders_[3], descs[3]);
    m->programs[kProgPrepass] = program_slots(shaders_[4], descs[4]);
    m->programs[kProgPrepassSkin] = program_slots(shaders_[5], descs[5]);
    // The morph target variants (M108.1, mesh_morph.glsl): optional; when the driver rejects one, the cut-out parts of a morphed mesh keep
    // their base shape (said once) and every other part of the material still draws.
    const gpu::ShaderDesc morphDescs[6] = {
        gpu::generated_shader_desc(device, mesh_clip_mesh_morph_shader_desc),
        gpu::generated_shader_desc(device, mesh_clip_mesh_skin_morph_shader_desc),
        gpu::generated_shader_desc(device, mesh_clip_shadow_morph_shader_desc),
        gpu::generated_shader_desc(device, mesh_clip_shadow_skin_morph_shader_desc),
        gpu::generated_shader_desc(device, mesh_clip_prepass_morph_shader_desc),
        gpu::generated_shader_desc(device, mesh_clip_prepass_skin_morph_shader_desc)};
    const char* morphLabels[6] = {"mesh_clip_mesh_morph",    "mesh_clip_mesh_skin_morph",
                                  "mesh_clip_shadow_morph",  "mesh_clip_shadow_skin_morph",
                                  "mesh_clip_prepass_morph", "mesh_clip_prepass_skin_morph"};
    bool morphOk = true;
    for (int i = 0; i < 6; ++i) {
        gpu::Shader& sh = shaders_[6 + i];
        sh = make_shader(device, morphDescs[i], morphLabels[i]);
        if (sh.id && device.state(sh) == gpu::ResourceState::Valid) {
            m->programs[morph_program_slot(kProgMesh + i)] = program_slots(sh, morphDescs[i]);
        } else {
            if (sh.id) device.destroy_shader(sh);
            sh = {};
            morphOk = false;
        }
    }
    if (!morphOk)
        FA_WARN(
            "render",
            "Some morph target programs of the materials with alphaMode \"clip\" could not be built for this graphics "
            "backend (see the sokol log lines above): the cut-out parts of a morphed mesh keep their base shape in "
            "those passes. Hint: update the graphics driver (Mesa: try LIBGL_ALWAYS_SOFTWARE=1).");
    material_ = std::move(m);
    state_ = 1;
    return material_.get();
}

MaterialAsset* ClipMaterial::wind(gpu::Device& device) {
    if (windState_ != 0) return windState_ > 0 ? windMaterial_.get() : nullptr;
    device_ = &device;
    const gpu::GeneratedShader vertexOf[3] = {mesh_clip_wind_mesh_shader_desc, mesh_clip_wind_shadow_shader_desc,
                                              mesh_clip_wind_prepass_shader_desc};
    const gpu::GeneratedShader fragmentOf[3] = {mesh_clip_mesh_shader_desc, mesh_clip_shadow_shader_desc,
                                                mesh_clip_prepass_shader_desc};
    const int slots[3] = {kProgMesh, kProgShadow, kProgPrepass};
    const char* labels[3] = {"mesh_clip_wind_mesh", "mesh_clip_wind_shadow", "mesh_clip_wind_prepass"};
    auto m = clip_asset("<clip wind>");
    m->uv1 = true;  // the wind channel: the pipelines lay it out, the draw binds it (bind_wind_stream)
    for (int i = 0; i < 3; ++i) {
        const gpu::ShaderDesc desc = with_vertex_stage(gpu::generated_shader_desc(device, fragmentOf[i]),
                                                       gpu::generated_shader_desc(device, vertexOf[i]));
        windShaders_[i] = make_shader(device, desc, labels[i]);
        if (!windShaders_[i].id || device.state(windShaders_[i]) != gpu::ResourceState::Valid) {
            for (gpu::Shader& s : windShaders_) {
                if (s.id) device.destroy_shader(s);
                s = {};
            }
            windState_ = -1;
            FA_ERROR("render",
                     "The wind program of the materials with alphaMode \"clip\" could not be built for this graphics "
                     "backend (see the sokol log lines above), so no plant sways. Hint: update the graphics driver "
                     "(Mesa: try LIBGL_ALWAYS_SOFTWARE=1).");
            return nullptr;
        }
        m->programs[slots[i]] = program_slots(windShaders_[i], desc);
    }
    windMaterial_ = std::move(m);
    windState_ = 1;
    return windMaterial_.get();
}

void ClipMaterial::destroy() {
    material_.reset();
    windMaterial_.reset();
    for (gpu::Shader& s : shaders_) {
        if (s.id && device_) device_->destroy_shader(s);
        s = {};
    }
    for (gpu::Shader& s : windShaders_) {
        if (s.id && device_) device_->destroy_shader(s);
        s = {};
    }
    state_ = 0;
    windState_ = 0;
    device_ = nullptr;
}

}  // namespace fa::render
