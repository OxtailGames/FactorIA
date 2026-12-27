// Light functions (Light.function, M127.3; docs/rendering/RENDERING_LIGHT_FUNCTIONS.md): the material of kind "light" of
// each light that is seen, its tile in the light atlas and the pass that draws the tiles that are due.
#include <algorithm>
#include <cstring>

#include "fa/core/features.h"
#include "fa/core/log.h"
#include "render_internal.h"
#include "renderer_impl.h"

namespace fa {

using namespace render;

MaterialAsset* Renderer::Impl::light_function_material(const std::string& path) {
    static const std::string kKind = "material-feature";
    if (!feature_on(player_features(), Feature::CustomShaders)) {
        if (assets->failure_logged(kKind, path)) return nullptr;  // every frame: the Error is built once
        const Error why =
            feature_unavailable_error("Light.function '" + path + "'", Feature::CustomShaders, "the function");
        assets->note_failure("material-feature", path, why.message, why.hint);
        return nullptr;
    }
    if (!gpu.device().pixel_format_caps(gpu::PixelFormat::Rgba16F).render) {
        if (warnedLightFunction.insert(std::string()).second)
            FA_WARN("render", "this GPU cannot draw into RGBA16F textures, which light functions need: the lights "
                              "with a Light.function shine without it.");
        return nullptr;
    }
    MaterialAsset* m = assets->material(path);
    const bool light = m && m->ok && m->kind == MaterialKind::Light;
    if (light && m->programs[0].shader.id != 0) {
        warnedLightFunction.erase(path);  // a good one is back: the next bad one is reported again
        return m;
    }
    if (std::find(stats.materialFallbacks.begin(), stats.materialFallbacks.end(), path) ==
        stats.materialFallbacks.end())
        stats.materialFallbacks.push_back(path);
    // Another kind, or one with no GPU program (the build error of a broken one is logged by Assets).
    if (m && m->ok && warnedLightFunction.insert(path).second) {
        if (light)
            FA_ERROR("render",
                     "Light.function '{}' built but has no GPU program, so its lights shine without it. Hint: run "
                     "`factoria validate` and check the graphics driver log lines above.",
                     path);
        else
            FA_ERROR("render",
                     "Light.function '{}' is a \"{}\" material, not a \"light\" one, so its lights shine without it. "
                     "Hint: set \"kind\": \"light\" in the material (docs/rendering/RENDERING_LIGHT_FUNCTIONS.md), or "
                     "point Light.function at a light function.",
                     path, material_kind_name(m->kind));
    }
    return nullptr;
}

void Renderer::Impl::request_light_functions(std::vector<LightFunctionUse>& uses, bool linear) {
    for (LightFunctionUse& use : uses) {
        LightFunctionContent content;
        content.material = use.material->path;
        content.params = use.params->dump();
        content.shape = use.shape;
        content.tanOuter = use.shape == LightFunctionShape::Spot ? use.tanOuter : 0.0f;
        content.linear = linear;
        use.slot = lightFunctions.request(content, *use.params, frameSerial);
        if (use.slot >= 0) {
            lightAtlas.request(content.cube() ? LightAtlasKind::FunctionCube : LightAtlasKind::Function,
                               LightFunctionSlots::key(use.slot));
        } else if (!warnedLightFunctionLimit) {
            warnedLightFunctionLimit = true;
            FA_WARN("render",
                    "too many different light functions in view: {} pictures of spot and directional lights and {} of "
                    "point lights are drawn at most, so the other lights shine without theirs. Hint: give lights the "
                    "same function and functionParams, which share one picture.",
                    kMaxLightFunctionTiles, kMaxLightFunctionCubes);
        }
    }
}

void Renderer::Impl::draw_light_functions(const std::vector<LightFunctionUse>& uses, const std::string& passName,
                                          float time, bool linear) {
    if (!lightAtlas.drawable()) return;
    struct Draw {
        MaterialAsset* material;
        LightAtlasRect rect;
        LightFunctionParams ub;
        float params[kMaterialBlockRows][4];
        TextureAsset* textures[kMaxMaterialTextures];
    };
    std::vector<Draw> draws;
    std::vector<LightFunctionWanted> wanted;
    for (const LightFunctionUse& use : uses) {
        if (use.slot < 0) continue;
        const bool cube = use.shape == LightFunctionShape::Point;
        const LightAtlasRect* r = lightAtlas.rect(cube ? LightAtlasKind::FunctionCube : LightAtlasKind::Function,
                                                  LightFunctionSlots::key(use.slot));
        if (!r || std::any_of(wanted.begin(), wanted.end(), [&](const auto& w) { return w.slot == use.slot; }))
            continue;
        const LightFunctionSlot& slot = lightFunctions.slot(use.slot);
        MaterialAsset& mat = *use.material;
        const MaterialProgram& prog = mat.programs[0];
        Draw d{};
        d.material = &mat;
        d.rect = *r;
        d.ub.tile[0] = float(r->x);
        d.ub.tile[1] = float(r->y);
        d.ub.tile[2] = float(int(use.shape));
        d.ub.tile[3] = slot.what.tanOuter;
        d.ub.time[0] = time;
        d.ub.cspace[0] = linear ? 1.0f : 0.0f;
        pack_material_params(mat, slot.params, d.params, "functionParams", "Light");
        // What the picture was drawn from: a rebuilt material or a texture that arrived or was reloaded draws it again.
        std::uint64_t generation = 1469598103934665603ull;
        auto mix = [&](std::uint64_t v) { generation = (generation ^ v) * 1099511628211ull; };
        mix(std::uint64_t(mat.generation));
        for (std::size_t i = 0; i < mat.textures.size() && i < std::size_t(kMaxMaterialTextures); ++i) {
            const int view = kMaterialSkyFirstView + int(i), smp = kMaterialSkyFirstSampler + int(i);
            if (!((prog.viewMask >> view) & 1u) || !((prog.samplerMask >> smp) & 1u)) continue;
            d.textures[i] = material_texture(mat, int(i), slot.params, *assets, "functionParams", "Light");
            if (!d.textures[i]) continue;
            mix(d.textures[i]->gpu_view().id);
            // A camera's picture or a compute image changes under the same view: drawn again in every frame.
            if (d.textures[i]->live) mix(frameSerial);
        }
        wanted.push_back({use.slot, generation, mat.animated});
        draws.push_back(d);
    }

    if (lightFunctionFrame != frameSerial) {
        lightFunctionFrame = frameSerial;
        lightFunctionDrawn = 0;
    }
    const std::vector<int> due = lightFunctions.take_due(wanted, lightAtlas.bakes(), time, lightFunctionDrawn);
    lightFunctionDrawn += int(due.size());
    const gpu::View seed = lightAtlas.seed_view();
    if (!seed.id && due.empty()) return;
    std::vector<Draw> now;
    for (std::size_t i = 0; i < draws.size(); ++i)
        if (std::find(due.begin(), due.end(), wanted[i].slot) != due.end()) now.push_back(draws[i]);
    lightAtlas.seeded();  // the copy is recorded by the pass added here; the source lives until the frame has run

    PassDesc pass = pass_into(lightAtlas.target(), "light-functions");
    pass.colorLoad = seed.id ? gpu::LoadAction::DontCare : gpu::LoadAction::Load;
    pass.colorStore = gpu::StoreAction::Store;
    GraphPass p;
    p.name = passName;
    p.sideEffect = true;  // the atlas is not a resource of the graph; declared before the passes that read it
    p.execute = [this, pass, seed, now = std::move(now)](const PassContext&) {
        gpu::CommandList& cl = gpu.commands();
        cl.begin_pass(pass);
        if (seed.id) {
            cl.set_pipeline(gpu.blit_keep_pipeline(pass.format));
            gpu::Bindings b;
            b.vertexBuffers[0] = gpu.fullscreen_triangle();
            b.views[VIEW_blit_tex] = seed;
            b.samplers[SMP_blit_smp] = gpu.sampler(SamplerKind::Nearest);
            cl.set_bindings(b);
            blit_blit_vs_params_t vu{};
            vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
            apply_uniforms(cl, UB_blit_blit_vs_params, vu);
            const blit_blit_fs_params_t fu{};
            apply_uniforms(cl, UB_blit_blit_fs_params, fu);
            cl.draw(0, 3, 1);
            ++stats.drawCalls;
        }
        // Row 0 of the atlas is the first row of the texture on every backend, so gl_FragCoord is the texel.
        const bool topLeft = !gpu.is_gl();  // GL counts a viewport from the bottom, the last row
        for (const Draw& d : now) {
            const MaterialProgram& prog = d.material->programs[0];
            cl.set_viewport(d.rect.x, d.rect.y, d.rect.w, d.rect.h, topLeft);
            cl.set_scissor(d.rect.x, d.rect.y, d.rect.w, d.rect.h, topLeft);
            cl.set_pipeline(gpu.sky_pipeline(pass.format, prog.shader));
            gpu::Bindings b;
            b.vertexBuffers[0] = gpu.fullscreen_triangle();
            for (std::size_t i = 0; i < d.material->textures.size() && i < std::size_t(kMaxMaterialTextures); ++i) {
                if (!d.textures[i]) continue;
                b.views[kMaterialSkyFirstView + int(i)] = d.textures[i]->gpu_view();
                b.samplers[kMaterialSkyFirstSampler + int(i)] = gpu.sampler(d.material->textures[i].sampler);
            }
            cl.set_bindings(b);
            if (prog.has_ub(kLightFunctionUb)) apply_uniforms(cl, kLightFunctionUb, d.ub);
            if (prog.has_ub(kMaterialUbFragment))
                cl.set_uniforms(
                    kMaterialUbFragment,
                    gpu::Range{d.params, std::min<std::size_t>(prog.ubSize[kMaterialUbFragment], sizeof(d.params))});
            cl.draw(0, 3, 1);
            ++stats.drawCalls;
        }
        cl.end_pass();
    };
    graph.add_pass(std::move(p));
}

}  // namespace fa
