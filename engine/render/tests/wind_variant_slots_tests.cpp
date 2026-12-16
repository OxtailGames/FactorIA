// The wind variants of the engine's shadow, prepass and G-buffer programs (M111.2b, mesh_wind.glsl) are drawn with the slots of the plain
// programs (Gpu::prepass_program: the draw binds the uniform blocks, views and samplers that program declares and no others), so a variant
// that declared another set would read a binding the draw never made. This reads the generated descs of every backend this build compiled.
#include <doctest.h>

#include <cstdint>
#include <string>

#include "gpu/sokol_shaders.h"
#include "shaders/mesh.glsl.h"

namespace {

struct Slots {
    std::uint32_t ubMask = 0, viewMask = 0, samplerMask = 0;
    std::uint32_t ubSize[SG_MAX_UNIFORMBLOCK_BINDSLOTS] = {};
};

Slots slots_of(const sg_shader_desc& d) {
    Slots s;
    for (int i = 0; i < SG_MAX_UNIFORMBLOCK_BINDSLOTS; ++i)
        if (d.uniform_blocks[i].stage != SG_SHADERSTAGE_NONE) {
            s.ubMask |= 1u << i;
            s.ubSize[i] = d.uniform_blocks[i].size;
        }
    for (int i = 0; i < SG_MAX_VIEW_BINDSLOTS; ++i)
        if (d.views[i].texture.stage != SG_SHADERSTAGE_NONE || d.views[i].storage_buffer.stage != SG_SHADERSTAGE_NONE ||
            d.views[i].storage_image.stage != SG_SHADERSTAGE_NONE)
            s.viewMask |= 1u << i;
    for (int i = 0; i < SG_MAX_SAMPLER_BINDSLOTS; ++i)
        if (d.samplers[i].stage != SG_SHADERSTAGE_NONE) s.samplerMask |= 1u << i;
    return s;
}

using DescFn = const sg_shader_desc* (*)(sg_backend);

// Every backend the generated header holds a desc for must agree; at least one has to exist.
void same_slots(const char* what, DescFn plain, DescFn variant) {
    int compared = 0;
    for (sg_backend b : {SG_BACKEND_GLCORE, SG_BACKEND_GLES3, SG_BACKEND_D3D11, SG_BACKEND_METAL_MACOS,
                         SG_BACKEND_METAL_IOS, SG_BACKEND_METAL_SIMULATOR, SG_BACKEND_WGPU, SG_BACKEND_VULKAN}) {
        const sg_shader_desc* p = plain(b);
        const sg_shader_desc* v = variant(b);
        if (!p || !v) continue;
        INFO(what << ", backend " << int(b));
        const Slots a = slots_of(*p), c = slots_of(*v);
        CHECK(a.ubMask == c.ubMask);
        CHECK(a.viewMask == c.viewMask);
        CHECK(a.samplerMask == c.samplerMask);
        for (int i = 0; i < SG_MAX_UNIFORMBLOCK_BINDSLOTS; ++i) CHECK(a.ubSize[i] == c.ubSize[i]);
        ++compared;
    }
    INFO(what);
    CHECK(compared > 0);
}

}  // namespace

TEST_CASE("wind variants: the shadow, prepass and G-buffer wind programs declare the slots of the programs they vary "
          "(M111.2b)") {
    same_slots("shadow", &mesh_shadow_shader_desc, &mesh_shadow_wind_shader_desc);
    same_slots("prepass", &mesh_prepass_shader_desc, &mesh_prepass_wind_shader_desc);
    // the dither variants declare the slots of the plain prepass (Gpu::prepass_program), the wind one of them too
    same_slots("prepass lod", &mesh_prepass_lod_shader_desc, &mesh_prepass_wind_lod_shader_desc);
    same_slots("prepass vs prepass lod", &mesh_prepass_shader_desc, &mesh_prepass_lod_shader_desc);
    same_slots("gbuffer", &mesh_gbuffer_shader_desc, &mesh_gbuffer_wind_shader_desc);
}
