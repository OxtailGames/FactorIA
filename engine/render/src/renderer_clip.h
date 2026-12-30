// The material a standard material with alphaMode "clip" is drawn with (M82-H2b, shaders/mesh_clip.glsl): the six programs of the engine's mesh
// template compiled with FA_ALPHA_CLIP (and their morph target variants, M108.1: kProgMeshMorph ..), in an in-memory MaterialAsset the draw substitutes for a part of a MeshRenderer with no material of its
// own (renderer_draw.cpp part_draw), so the colour, shadow and prepass programs all cut the same holes.
#pragma once

#include <memory>

#include "render_internal.h"

namespace fa::render {

class ClipMaterial {
public:
    // The material, made on first use; null when the GPU rejects the shaders (said once, and the parts are drawn opaque).
    MaterialAsset* get(gpu::Device& device);
    // The material of the leaf cards that sway: the fragment stages of get()'s colour, shadow and prepass programs with the vertex stages
    // that read the wind channel of the part (mesh_clip_wind.glsl), in the uv1 buffer. Built on first use; null when the GPU rejects them
    // (said once). It has no skinned and no morph programs: those parts hold still.
    MaterialAsset* wind(gpu::Device& device);
    // The description of the engine's clip program of a pass of mesh clusters, which takes its fragment stage from it.
    static gpu::ShaderDesc fragment_desc(const gpu::Device& device, ClusterProgram which);
    void destroy();

private:
    std::unique_ptr<MaterialAsset> material_;
    // mesh, mesh_skin, shadow, shadow_skin, prepass, prepass_skin, then their morph target variants (M108.1; empty when not built)
    gpu::Shader shaders_[12]{};
    std::unique_ptr<MaterialAsset> windMaterial_;
    gpu::Shader windShaders_[3]{};  // mesh, shadow, prepass
    gpu::Device* device_ = nullptr;
    int state_ = 0;      // 0 = not tried, 1 = built, -1 = failed (said once)
    int windState_ = 0;  // the same for wind()
};

}  // namespace fa::render
