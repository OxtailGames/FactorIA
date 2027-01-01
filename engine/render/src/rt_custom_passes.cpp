#include "rt_custom_passes.h"

#include <cmath>
#include <algorithm>
#include <tuple>
#include <unordered_map>

#include "fa/core/engine_version.h"
#include "fa/core/log.h"
#include "fa/render/rt_custom.h"

namespace fa::render {

namespace {

// The fa_rt_frame block of a material pass (tools/common/src/shaders_generate_rt.cpp).
struct RtCustomUniforms {
    float time[4];
    float weather[4];
    float weather2[4];
    float camera[4];
    float retro[4];
    std::int32_t info[4];  // the pass + 1, the records of the band
};
static_assert(sizeof(RtCustomUniforms) == 96);

}  // namespace

const RtCustomMaterials::Twin& RtCustomMaterials::twin_of(MaterialAsset& material, Assets& assets, Gpu& gpu) {
    Twin& t = twins_[material.path];
    if (t.generation == material.generation && !t.pending) return t;
    if (t.generation != material.generation) {
        if (t.program.shader.id) gpu.destroy_shader(t.program.shader);
        t = Twin{};
        t.generation = material.generation;
    }
    auto warn = [&](const std::string& why) {
        t.broken = true;
        FA_WARN("render",
                "Ray tracing: the surface() of material '{}' cannot run at a ray hit, so reflections and per-pixel GI "
                "show it with its constants. {}",
                material.path, why);
    };
    const std::optional<Result<Json>> read = assets.rt_material_twin(material.path, material.generation);
    t.pending = !read;
    if (!read) return t;  // still compiling: the hits keep the constants until a later frame
    if (!read->ok()) {
        // A compile error's text already ends with its hint.
        const Error& error = read->error();
        const bool said = error.hint.empty() || error.message.find(error.hint) != std::string::npos;
        warn(error.message + (said ? "" : " Hint: " + error.hint));
        return t;
    }
    const Json& twin = **read;
    const auto version = twin.find("rtSurface");
    if (version != twin.end() && *version == 0) {  // no surface(), or an export that could not compile it
        const auto reason = twin.find("reason");
        if (reason != twin.end() && reason->is_string()) warn(reason->get<std::string>());
        return t;
    }
    const auto programs = twin.find("programs");
    const auto engine = twin.find("engine");
    if (version == twin.end() || *version != kRtCustomTwinVersion || engine == twin.end() ||
        *engine != FA_ENGINE_VERSION || programs == twin.end() || !programs->is_object() || !programs->contains("cs")) {
        warn("Its compiled shader was made by another version of factoria. Hint: export the game again.");
        return t;
    }
    const int workgroup[3]{int(kRtCustomGroupSize), 1, 1};
    std::vector<std::string> textureNames;
    for (const MaterialTextureDef& d : material.textures) textureNames.push_back(d.name);
    Result<MaterialProgram> made = make_material_program(gpu.device(), material.path + " at ray hits",
                                                         programs->at("cs"), workgroup, &textureNames);
    if (!made.ok()) {
        warn(made.error().message);
        return t;
    }
    t.program = *made;
    t.ok = true;
    return t;
}

void RtCustomMaterials::plan(std::vector<RtCustomUse>& uses, std::vector<float>& values, int maxPasses, Assets& assets,
                             Gpu& gpu) {
    slots_.clear();
    dropped_ = failed_ = 0;
    if (maxPasses <= 0) return;
    white_ = assets.white();
    // The uses by what a pass binds: the material and its textures.
    struct Group {
        MaterialAsset* material = nullptr;
        std::vector<TextureAsset*> textures;
        float dist = 0.0f;
        std::vector<std::size_t> uses;
    };
    std::vector<Group> groups;  // in the order of the uses: every run has the same
    std::map<std::pair<const MaterialAsset*, std::vector<TextureAsset*>>, std::size_t> byKey;
    std::vector<TextureAsset*> textures;
    for (std::size_t u = 0; u < uses.size(); ++u) {
        RtCustomUse& use = uses[u];
        MaterialAsset& m = *use.material;
        textures.clear();
        for (std::size_t i = 0; i < m.textures.size(); ++i)
            textures.push_back(material_texture(m, int(i), *use.overrides, assets));
        const auto [it, added] = byKey.try_emplace({&m, textures}, groups.size());
        if (added) groups.push_back({&m, textures, use.dist, {}});
        Group& g = groups[it->second];
        g.dist = std::min(g.dist, use.dist);
        g.uses.push_back(u);
    }
    // The nearest first, with the margin of those that had a pass; ties by path, then by order.
    std::vector<std::size_t> order(groups.size());
    std::vector<float> rank(groups.size());
    for (std::size_t i = 0; i < order.size(); ++i) {
        order[i] = i;
        const Group& g = groups[i];
        const float dist = std::isnan(g.dist) ? 0.0f : g.dist;
        rank[i] = rt_custom_rank(dist, had_.count({g.material, g.textures}) > 0);
    }
    std::stable_sort(order.begin(), order.end(), [&](std::size_t a, std::size_t b) {
        return std::tie(rank[a], groups[a].material->path) < std::tie(rank[b], groups[b].material->path);
    });
    had_.clear();
    int waiting = 0;  // materials still compiling: each holds its place, so what ends first does not decide the passes
    std::unordered_map<std::size_t, std::uint32_t> rowsOf;  // by the hash of the overrides, within one group
    for (const std::size_t i : order) {
        const Group& g = groups[i];
        MaterialAsset& m = *g.material;
        if (int(slots_.size()) + waiting >= maxPasses) {
            // Known to have no pass to give: not counted as left out by the limit.
            const auto known = twins_.find(m.path);
            if (known == twins_.end() || known->second.generation != m.generation || known->second.ok) ++dropped_;
            continue;
        }
        const Twin& twin = twin_of(m, assets, gpu);
        if (!twin.ok) {
            failed_ += twin.broken ? 1 : 0;
            if (twin.pending) {
                ++waiting;
                had_.insert({&m, g.textures});
            }
            continue;
        }
        const int slot = int(slots_.size());
        slots_.push_back({&m, &twin, g.textures});
        had_.insert({&m, g.textures});
        rowsOf.clear();
        const std::size_t params = std::min<std::size_t>(m.params.size(), kMaxMaterialParams);
        for (const std::size_t u : g.uses) {
            RtCustomUse& use = uses[u];
            use.slot = slot;
            const std::uint32_t row = std::uint32_t(values.size() / 4);
            if (m.instanceVec4 == 0) {  // the items with the same overrides read the same rows
                const auto [it, added] = rowsOf.try_emplace(use.paramsHash, row);
                use.firstRow = it->second;
                if (!added) continue;
            } else {
                use.firstRow = row;
            }
            float block[kMaxMaterialParams][4]{};
            pack_material_params(m, *use.overrides, block);
            values.insert(values.end(), &block[0][0], &block[0][0] + params * 4);
            if (m.instanceVec4 > 0) {
                float inst[kMaxInstanceVec4 * 4]{};
                pack_instance_params(m, *use.overrides, inst);
                values.insert(values.end(), inst, inst + std::size_t(m.instanceVec4) * 4);
            }
        }
    }
    if (dropped_ > 0 && !warnedLimit_) {
        warnedLimit_ = true;
        FA_WARN("render",
                "Ray tracing: render.rayTracing.maxCustomMaterials is {}, so {} more pass(es) the scene's custom "
                "materials need are left out and show the constants in reflections and per-pixel GI (the farthest from "
                "the main camera; a material used with other textures is a pass of its own). Hint: raise it, or set it "
                "to 0 to run none.",
                maxPasses, dropped_);
    }
}

gpu::View RtCustomMaterials::hits(Gpu& gpu, std::uint64_t bytes) {
    gpu::Device& device = gpu.device();
    if (hitsView_.id && hitsBytes_ >= bytes) return hitsView_;
    if (hitsView_.id) device.destroy_view(hitsView_);
    if (hits_.id) device.destroy_buffer(hits_);
    hitsView_ = {};
    hits_ = {};
    hitsBytes_ = 0;
    gpu::BufferDesc bd{};
    bd.size = std::size_t(bytes);
    bd.usage.storageBuffer = true;
    bd.usage.indirect = true;  // the group counts the kernel writes
    bd.usage.copyDst = true;   // no initial data: the kernel writes it before anything reads it
    bd.label = "rt custom material hits";
    hits_ = device.make_buffer(bd);
    if (device.state(hits_) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = hits_;
        vd.storageBuffer.structureStride = 4;
        vd.label = "rt custom material hits view";
        hitsView_ = device.make_view(vd);
    }
    if (!hitsView_.id || device.state(hitsView_) != gpu::ResourceState::Valid) {
        if (hitsView_.id) device.destroy_view(hitsView_);
        if (hits_.id) device.destroy_buffer(hits_);
        hitsView_ = {};
        hits_ = {};
        if (!warnedHits_) {
            warnedHits_ = true;
            FA_WARN("render",
                    "Ray tracing: the {} MB hit buffer of the custom materials could not be reserved (out of graphics "
                    "memory), so reflections and per-pixel GI show their constants. Hint: lower the render resolution, "
                    "or set render.rayTracing.maxCustomMaterials to 0.",
                    (bytes + (1u << 20) - 1) >> 20);
        }
        return {};
    }
    hitsBytes_ = bytes;
    return hitsView_;
}

int RtCustomMaterials::dispatch(Gpu& gpu, gpu::CommandList& list, gpu::View hits, gpu::View rows,
                                std::uint32_t capacity, const std::string& name, const Vec3& camera) const {
    int recorded = 0;
    for (std::size_t s = 0; s < slots_.size(); ++s) {
        const Slot& slot = slots_[s];
        const MaterialProgram& prog = slot.twin->program;
        const gpu::Pipeline pip = gpu.compute_pipeline(prog.shader);
        if (gpu.device().state(pip) != gpu::ResourceState::Valid) continue;
        gpu::Bindings b{};
        if (prog.viewMask & 1u) b.views[0] = hits;
        if (prog.viewMask & 2u) b.views[1] = rows;
        for (std::size_t i = 0; i < slot.textures.size(); ++i) {
            const int view = int(2 + i);
            TextureAsset* tex = slot.textures[i];
            if (!tex || !tex->gpu_view().id) tex = white_;
            if ((prog.viewMask >> view) & 1u) b.views[view] = tex->gpu_view();
            if ((prog.samplerMask >> i) & 1u) b.samplers[i] = gpu.sampler(slot.material->textures[i].sampler);
        }
        RtCustomUniforms u{};
        u.time[0] = frame_.time;
        for (int c = 0; c < 4; ++c) {
            u.weather[c] = frame_.weather[c];
            u.weather2[c] = frame_.weather2[c];
        }
        u.camera[0] = camera.x;
        u.camera[1] = camera.y;
        u.camera[2] = camera.z;
        u.retro[2] = frame_.linear ? 1.0f : 0.0f;
        u.info[0] = std::int32_t(s + 1);
        u.info[1] = std::int32_t(capacity);
        list.begin_compute_pass(name.c_str());
        list.set_pipeline(pip);
        list.set_bindings(b);
        if (prog.has_ub(0)) list.set_uniforms(0, gpu::Range{&u, sizeof u});
        // The groups the kernel counted for this pass: none where no ray met its material.
        list.dispatch_indirect(hits_, std::size_t(rt_custom_args_offset(capacity, std::uint32_t(s + 1))));
        list.end_pass();
        ++recorded;
    }
    return recorded;
}

void RtCustomMaterials::release(Gpu& gpu) {
    for (auto& [path, t] : twins_)
        if (t.program.shader.id) gpu.destroy_shader(t.program.shader);
    twins_.clear();
    slots_.clear();
    had_.clear();
    dropped_ = failed_ = 0;
    warnedLimit_ = warnedHits_ = false;
    if (hitsView_.id) gpu.device().destroy_view(hitsView_);
    if (hits_.id) gpu.device().destroy_buffer(hits_);
    hitsView_ = {};
    hits_ = {};
    hitsBytes_ = 0;
}

}  // namespace fa::render
