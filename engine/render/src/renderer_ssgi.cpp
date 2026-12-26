#include "renderer_ssgi.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/core/log.h"

#include "fullscreen_gpu.h"
#include "gpu/sokol_shaders.h"
#include "postprocess_resolve.h"
#include "shader_cache.h"
#include "shaders/ssgi.glsl.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fa::render {

namespace {

// A build for a phone or for the web.
#if defined(__ANDROID__) || defined(__EMSCRIPTEN__) || (defined(TARGET_OS_IPHONE) && TARGET_OS_IPHONE)
constexpr bool kSmallDevice = true;
#else
constexpr bool kSmallDevice = false;
#endif

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

constexpr float kMaxIntensity = 4.0f;
constexpr float kMinRadius = 0.01f;
constexpr float kMaxRadius = 50.0f;
constexpr float kMaxLight = 32.0f;    // the most one sample of light may be (a firefly of an emissive or a highlight)
constexpr float kMaxHistory = 32.0f;  // frames
constexpr float kDepthTolerance = 0.05f;  // of the depth: how far a history texel may be from where the surface was
constexpr float kPlaneTolerance = 0.02f;  // of the depth: the blur and the upsample
constexpr int kPhases = 8;                // the noise pattern repeats after this many frames
constexpr std::uint64_t kBudgetBytes = 384ull << 20;  // every camera's history together
constexpr gpu::PixelFormat kFormat = gpu::PixelFormat::Rgba16F;

struct QualityInfo {
    int scale, slices, steps;
};
// Low: half resolution, 1 slice x 8 steps. Medium: 2 x 8. High: 3 x 10. Ultra: full resolution, 3 x 12.
QualityInfo quality_info(int quality) {
    switch (std::clamp(quality, 0, 3)) {
        case 0: return {2, 1, 8};
        case 1: return {2, 2, 8};
        case 2: return {2, 3, 10};
        default: return {1, 3, 12};
    }
}

// One full-screen triangle into `pd` with the textures at their slots of ssgi.glsl and the fragment uniform block.
void draw(gpu::CommandList& list, Gpu& gpu, gpu::Pipeline pipe, const PassDesc& pd,
          std::initializer_list<std::pair<int, gpu::View>> views, int ub, const void* data, std::size_t size) {
    list.begin_pass(pd);
    list.set_pipeline(pipe);
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    for (const auto& v : views) b.views[v.first] = v.second;
    b.samplers[SMP_ssgi_smp] = gpu.sampler(SamplerKind::Nearest);
    list.set_bindings(b);
    const ssgi_ssgi_vs_params_t vs{{gpu.is_gl() ? 1.0f : 0.0f, 0.0f, 0.0f, 0.0f}};
    list.set_uniforms(UB_ssgi_ssgi_vs_params, gpu::Range{&vs, sizeof(vs)});
    list.set_uniforms(ub, gpu::Range{data, size});
    list.draw(0, 3, 1);
    list.end_pass();
}

PassDesc into(const Target& t, const char* label) {
    PassDesc pd = pass_into(t, label);
    pd.colorLoad = gpu::LoadAction::Clear;
    pd.clearColor = gpu::Color{0.0f, 0.0f, 0.0f, 0.0f};
    pd.colorStore = gpu::StoreAction::Store;
    return pd;
}

void set_camera(float* cam, float* lean, const SsaoCamera& c, bool gl) {
    cam[0] = c.halfX;
    cam[1] = c.halfY;
    cam[2] = c.ortho ? 1.0f : 0.0f;
    cam[3] = gl ? 1.0f : 0.0f;
    if (lean) {
        lean[0] = c.leanX;
        lean[1] = c.leanY;
        lean[2] = lean[3] = 0.0f;
    }
}

}  // namespace

SsgiSettings ssgi_from_stack(const PostStack& stack) {
    SsgiSettings s;
    if (!stack.has(PostEffect::Ssgi)) return s;
    const PostProcess& f = stack.fx;
    s.quality = std::clamp(int(f.ssgiQuality), 0, 3);
    s.intensity = std::clamp(finite_or(f.ssgiIntensity, 1.0f), 0.0f, kMaxIntensity);
    s.radius = std::clamp(finite_or(f.ssgiRadius, 2.0f), 0.0f, kMaxRadius);
    s.thickness = std::clamp(finite_or(f.ssgiThickness, 0.5f), 0.01f, 10.0f);
    s.enabled = s.intensity > 0.0f && s.radius >= kMinRadius;
    return s;
}

bool Ssgi::ready(Gpu& gpu) {
    if (state_ != 0) return state_ > 0;
    device_ = &gpu.device();
    gpu::Device& dev = *device_;
    const gpu::PixelFormatCaps caps = dev.pixel_format_caps(kFormat);
    bool ok = caps.render && caps.blend;
    if (ok) {
        shaders_[0] = make_shader(dev, gpu::generated_shader_desc(dev, ssgi_trace_shader_desc), "ssgi_trace");
        shaders_[1] = make_shader(dev, gpu::generated_shader_desc(dev, ssgi_temporal_shader_desc), "ssgi_temporal");
        shaders_[2] = make_shader(dev, gpu::generated_shader_desc(dev, ssgi_blur_shader_desc), "ssgi_blur");
        shaders_[3] = make_shader(dev, gpu::generated_shader_desc(dev, ssgi_upsample_shader_desc), "ssgi_upsample");
        shaders_[4] = make_shader(dev, gpu::generated_shader_desc(dev, ssgi_apply_shader_desc), "ssgi_apply");
        for (gpu::Shader sh : shaders_) ok = ok && dev.state(sh) == gpu::ResourceState::Valid;
    }
    if (!ok) {
        for (gpu::Shader& sh : shaders_) {
            if (sh.id) dev.destroy_shader(sh);
            sh = {};
        }
        state_ = -1;
        FA_ERROR("render",
                 "Screen-space global illumination is unavailable: this GPU has no RGBA16F targets that blend, "
                 "or its shaders failed to compile (see the sokol log lines above). The game renders without "
                 "it. Hint: update the graphics driver, or turn ssgiEnabled off.");
        return false;
    }
    state_ = 1;
    return true;
}

gpu::Pipeline Ssgi::pipeline(Prog prog, const TargetFormat& format) {
    for (const PipelineEntry& e : pipelines_)
        if (e.prog == prog && e.format == format) return e.pipeline;
    if (state_ <= 0 || !device_) return {};
    static constexpr const char* kLabels[] = {"ssgi-trace",    "ssgi-temporal",  "ssgi-blur",
                                              "ssgi-upsample", "ssgi-apply-add", "ssgi-apply-subtract"};
    const bool apply = prog == Prog::ApplyAdd || prog == Prog::ApplySubtract;
    const gpu::Shader shader = shaders_[apply ? 4 : int(prog)];
    gpu::Pipeline p;
    if (apply) {
        gpu::PipelineDesc d{};
        d.shader = shader;
        d.layout.attrs[0].format = gpu::VertexFormat::Float2;
        d.depth.compare = gpu::CompareFunc::Always;
        d.depth.writeEnabled = false;
        d.depth.pixelFormat = format.depth;
        d.colors[0].pixelFormat = format.color;
        d.colors[0].blend.enabled = true;
        d.colors[0].blend.srcFactorRgb = gpu::BlendFactor::One;
        d.colors[0].blend.dstFactorRgb = gpu::BlendFactor::One;
        d.colors[0].blend.opRgb =
            prog == Prog::ApplyAdd ? gpu::BlendOp::Add : gpu::BlendOp::ReverseSubtract;  // dst - src
        d.colors[0].blend.srcFactorAlpha = gpu::BlendFactor::Zero;                       // the picture's alpha stays
        d.colors[0].blend.dstFactorAlpha = gpu::BlendFactor::One;
        d.sampleCount = format.samples;
        d.faceWinding = gpu::FaceWinding::Ccw;
        d.label = kLabels[int(prog)];
        p = device_->make_pipeline(d);
    } else {
        p = make_triangle_pipeline(*device_, shader, format, kLabels[int(prog)]);
    }
    if (device_->state(p) != gpu::ResourceState::Valid)
        FA_ERROR("render", "failed to create pipeline '{}'", kLabels[int(prog)]);
    pipelines_.push_back({prog, format, p});
    return p;
}

void Ssgi::destroy(Slot& slot) {
    if (!device_) return;
    for (Target& t : slot.color) destroy_target(*device_, t);
    for (Target& t : slot.meta) destroy_target(*device_, t);
    slot.last = -1;
}

std::uint64_t Ssgi::history_bytes() const {
    std::uint64_t sum = 0;
    for (const auto& e : slots_) sum += std::uint64_t(e.second->w) * std::uint64_t(e.second->h) * 32u;
    return sum;
}

std::shared_ptr<Ssgi::Slot> Ssgi::slot_for(std::uint64_t key, int w, int h, int fullW, int fullH,
                                           const std::string& job) {
    std::shared_ptr<Slot> slot;
    if (const auto it = slots_.find(key); it != slots_.end()) slot = it->second;
    if (slot && slot->w == w && slot->h == h && slot->fullW == fullW && slot->fullH == fullH &&
        slot->color[0].valid(*device_) && slot->meta[1].valid(*device_))
        return slot;
    std::uint64_t used = 0;
    for (const auto& e : slots_)
        if (e.second != slot) used += std::uint64_t(e.second->w) * std::uint64_t(e.second->h) * 32u;
    if (slot) ++resets_;  // the camera's size changed
    if (!slot) slot = std::make_shared<Slot>();
    destroy(*slot);
    // Two sides, each a colour and a meta image of 8 bytes a texel; sizes are at most the device's largest texture.
    bool ok = used + std::uint64_t(w) * std::uint64_t(h) * 32u <= kBudgetBytes;
    for (int i = 0; i < 2 && ok; ++i) {
        TargetDesc d;
        d.label = "ssgi-history";
        d.width = w;
        d.height = h;
        d.colorFormat = kFormat;
        slot->color[i] = make_target(*device_, d);
        d.label = "ssgi-history-meta";
        slot->meta[i] = make_target(*device_, d);
        ok = slot->color[i].valid(*device_) && slot->meta[i].valid(*device_);
    }
    if (!ok) {
        destroy(*slot);
        slots_.erase(key);
        if (!warned_) {
            warned_ = true;
            FA_ERROR(
                "render",
                "Screen-space global illumination: camera '{}' needs a history of {}x{} and the renderer cannot hold "
                "it (the histories take at most {} MB, or the GPU refused the images). The camera renders without it. "
                "Hint: lower the render scale or ssgiQuality.",
                job, w, h, kBudgetBytes >> 20);
        }
        return nullptr;
    }
    slot->w = w;
    slot->h = h;
    slot->fullW = fullW;
    slot->fullH = fullH;
    slot->last = -1;
    slot->frames = 0;
    slots_[key] = slot;
    return slot;
}

void Ssgi::sweep(std::uint64_t serial) {
    for (auto it = slots_.begin(); it != slots_.end();) {
        if (it->second->planned + 1 < serial) {
            destroy(*it->second);
            it = slots_.erase(it);
        } else {
            ++it;
        }
    }
}

void Ssgi::forget_targets() {
    for (auto& e : slots_) destroy(*e.second);
    slots_.clear();
    warned_ = false;
}

void Ssgi::release() {
    forget_targets();
    if (device_) {
        for (PipelineEntry& e : pipelines_)
            if (e.pipeline.id) device_->destroy_pipeline(e.pipeline);
        for (gpu::Shader& sh : shaders_)
            if (sh.id) device_->destroy_shader(sh);
    }
    pipelines_.clear();
    for (gpu::Shader& sh : shaders_) sh = {};
    state_ = 0;
    device_ = nullptr;
}

#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4324)
#endif
int Ssgi::add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, const SsgiSettings& s, const SsgiFrame& f,
                     int* drawCalls, const std::string& job, SsgiApply* out, const std::function<void()>& before) {
    if (out) *out = SsgiApply{};
    if (!s.enabled || !out || !f.prepass.valid() || !f.albedo.valid() || !f.material.valid() || !f.ambient ||
        !f.scene.id)
        return 0;
    const bool whole = f.rect.whole(f.picW, f.picH);
    const int fullW = whole ? f.picW : f.rect.w, fullH = whole ? f.picH : f.rect.h;
    const int originX = whole ? 0 : f.rect.x, originY = whole ? 0 : f.rect.y;
    if (fullW < 1 || fullH < 1 || !ready(gpu)) return 0;
    // Phones, the web and GLES3: half resolution and fewer steps whatever the quality asked for.
    const gpu::Backend backend = gpu.device().backend();
    const bool light = kSmallDevice || backend == gpu::Backend::Gles3 || backend == gpu::Backend::WebGl2;
    const QualityInfo q = quality_info(light ? std::min(s.quality, 1) : s.quality);
    const int w = (fullW + q.scale - 1) / q.scale, h = (fullH + q.scale - 1) / q.scale;

    const std::shared_ptr<Slot> slot = slot_for(f.camKey, w, h, fullW, fullH, job);
    if (!slot) return 0;
    if (before) before();
    // The history is of use when it is the frame before's (the last frame's own for a capture) and nothing changed what the images mean.
    const std::uint64_t wanted = f.keep ? f.serial - 1 : f.serial;
    const bool history = (slot->last == 0 || slot->last == 1) && slot->serial == wanted &&
                         slot->sceneKey == f.sceneKey && slot->originShifts == f.originShifts &&
                         (f.prevValid || !f.keep);
    if (!history && slot->last >= 0 && f.keep) ++resets_;
    if (f.keep) slot->planned = f.serial;
    const std::uint64_t frames = history ? slot->frames : 0;

    TransientDesc td;
    td.width = w;
    td.height = h;
    td.format = TargetFormat{kFormat, gpu::PixelFormat::None, 1};
    auto transient = [&](const char* name, int tw, int th) {
        TransientDesc d = td;
        d.width = tw;
        d.height = th;
        d.label = job + "/" + name;
        return graph.create_transient(d);
    };
    const ResourceId traceRes = transient("ssgi-raw", w, h);
    const ResourceId tmpRes = transient("ssgi-tmp", w, h);
    const ResourceId blurRes = transient("ssgi-blurred", w, h);
    const ResourceId deltaRes = transient("ssgi-delta", fullW, fullH);

    // The accumulated colour and meta: the camera's history (a game frame), transients for a capture that leaves it alone.
    const int readIdx = history ? slot->last : -1;
    const int writeIdx = slot->last == 0 ? 1 : 0;
    ResourceId accRes, metaRes, histRes, histMetaRes;
    auto import = [&](const char* name, const Target& t) {
        TransientDesc d = td;
        d.label = job + "/" + name;
        return graph.import_target(d.label, t.color.id, d);
    };
    if (f.keep) {
        accRes = import("ssgi-history-out", slot->color[writeIdx]);
        metaRes = import("ssgi-meta-out", slot->meta[writeIdx]);
    } else {
        accRes = transient("ssgi-history-out", w, h);
        metaRes = transient("ssgi-meta-out", w, h);
    }
    if (readIdx >= 0) {
        histRes = import("ssgi-history-in", slot->color[readIdx]);
        histMetaRes = import("ssgi-meta-in", slot->meta[readIdx]);
    }

    int declared = 0;
    auto add = [&](const char* name, std::vector<ResourceId> reads, std::vector<ResourceId> writes, auto&& fn) {
        GraphPass gp;
        gp.name = job + "/" + name;
        gp.reads = std::move(reads);
        gp.writes = std::move(writes);
        gp.execute = std::forward<decltype(fn)>(fn);
        graph.add_pass(std::move(gp));
        ++declared;
    };

    Ssgi* self = this;
    Gpu* g = &gpu;
    TransientTargets* tt = &targets;
    const PrepassRef pre = f.prepass, vel = f.velocity, alb = f.albedo, mat = f.material;
    const gpu::View scene = f.scene;
    const bool gl = gpu.is_gl(), keep = f.keep;
    const float rect[4] = {float(originX), float(originY), float(f.picW), float(f.picH)};
    const float sizes[4] = {float(w), float(h), float(fullW), float(fullH)};

    // 1. trace
    {
        ssgi_ssgi_trace_params_t u{};
        set_camera(u.cam, u.lean, f.camera, gl);
        u.p[0] = s.radius;
        u.p[1] = float(q.slices);
        u.p[2] = float(q.steps);
        u.p[3] = s.thickness;
        std::copy(sizes, sizes + 4, u.sz);
        u.q[0] = float(q.scale);
        u.q[1] = float(frames % kPhases);
        u.q[2] = kMaxLight;
        std::copy(rect, rect + 4, u.rect);
        add("ssgi-trace", {pre.res, f.game}, {traceRes}, [=](const PassContext& c) {
            const Target* t = tt->get(c.handle(traceRes));
            const Target* pt = pre.target(c);
            if (!t || !pt) return;
            const PassDesc pd = into(*t, "ssgi-trace");
            draw(pass_list(c, *g), *g, self->pipeline(Prog::Trace, pd.format), pd,
                 {{VIEW_ssgi_pre_tex, pt->texView}, {VIEW_ssgi_scene_tex, scene}}, UB_ssgi_ssgi_trace_params, &u,
                 sizeof(u));
            ++*drawCalls;
        });
    }
    // 2. temporal
    {
        ssgi_ssgi_temporal_params_t u{};
        set_camera(u.cam, u.lean, f.camera, gl);
        set_camera(u.pcam, u.plean, history ? slot->camera : f.camera, gl);
        std::copy(sizes, sizes + 4, u.sz);
        u.p[0] = float(q.scale);
        u.p[1] = kMaxHistory;
        u.p[2] = kDepthTolerance;
        u.p[3] = history ? 1.0f : 0.0f;
        u.m[0] = vel.valid() ? 1.0f : 0.0f;
        const Mat4 toPrev = history ? slot->view * f.view.inverse() : Mat4{};
        std::copy(toPrev.m, toPrev.m + 16, u.to_prev);
        std::vector<ResourceId> reads{traceRes, pre.res};
        if (vel.valid()) reads.push_back(vel.res);
        if (readIdx >= 0) reads.insert(reads.end(), {histRes, histMetaRes});
        add("ssgi-temporal", std::move(reads), {accRes, metaRes}, [=](const PassContext& c) {
            const Target* cur = tt->get(c.handle(traceRes));
            const Target* pt = pre.target(c);
            const Target* vt = vel.valid() ? vel.target(c) : nullptr;
            const Target* out0 = keep ? &slot->color[writeIdx] : tt->get(c.handle(accRes));
            const Target* out1 = keep ? &slot->meta[writeIdx] : tt->get(c.handle(metaRes));
            if (!cur || !pt || !out0 || !out1 || (vel.valid() && !vt)) return;
            PassDesc pd = into(*out0, "ssgi-temporal");
            pd.color1 = out1->colorAtt;
            pd.format.color1 = out1->format.color;
            const gpu::View none = cur->texView;
            draw(pass_list(c, *g), *g, self->pipeline(Prog::Temporal, pd.format), pd,
                 {{VIEW_ssgi_cur_tex, cur->texView},
                  {VIEW_ssgi_pre_tex, pt->texView},
                  {VIEW_ssgi_vel_tex, vt ? vt->texView : none},
                  {VIEW_ssgi_hist_tex, readIdx >= 0 ? slot->color[readIdx].texView : none},
                  {VIEW_ssgi_histmeta_tex, readIdx >= 0 ? slot->meta[readIdx].texView : none}},
                 UB_ssgi_ssgi_temporal_params, &u, sizeof(u));
            ++*drawCalls;
        });
    }
    // 3. the blur: accumulated -> tmp -> blurred
    for (int pass = 0; pass < 2; ++pass) {
        ssgi_ssgi_blur_params_t u{};
        set_camera(u.cam, u.lean, f.camera, gl);
        std::copy(sizes, sizes + 4, u.sz);
        u.p[0] = float(q.scale);
        u.p[1] = kPlaneTolerance;
        u.p[2] = pass == 0 ? 1.0f : 0.0f;
        u.p[3] = pass == 0 ? 0.0f : 1.0f;
        const ResourceId from = pass == 0 ? accRes : tmpRes, to = pass == 0 ? tmpRes : blurRes;
        const char* name = pass == 0 ? "ssgi-blur-h" : "ssgi-blur-v";
        const bool fromSlot = keep && pass == 0;
        add(name, {from, metaRes}, {to}, [=](const PassContext& c) {
            const Target* src = fromSlot ? &slot->color[writeIdx] : tt->get(c.handle(from));
            const Target* mt = keep ? &slot->meta[writeIdx] : tt->get(c.handle(metaRes));
            const Target* t = tt->get(c.handle(to));
            if (!src || !mt || !t) return;
            const PassDesc pd = into(*t, name);
            draw(pass_list(c, *g), *g, self->pipeline(Prog::Blur, pd.format), pd,
                 {{VIEW_ssgi_cur_tex, src->texView}, {VIEW_ssgi_meta_tex, mt->texView}}, UB_ssgi_ssgi_blur_params, &u,
                 sizeof(u));
            ++*drawCalls;
        });
    }
    // 4. the upsample into the change of the picture
    {
        ssgi_ssgi_upsample_params_t u{};
        set_camera(u.cam, u.lean, f.camera, gl);
        std::copy(sizes, sizes + 4, u.sz);
        u.p[0] = float(q.scale);
        u.p[1] = s.intensity;
        u.p[2] = kPlaneTolerance;
        std::copy(rect, rect + 4, u.rect);
        for (int i = 0; i < 3; ++i) {  // the rows of the view's inverse rotation are the columns of the view's
            u.to_world0[i] = f.view.at(0, i);
            u.to_world1[i] = f.view.at(1, i);
            u.to_world2[i] = f.view.at(2, i);
        }
        const SsgiAmbient* ambient = f.ambient;
        add("ssgi-upsample", {blurRes, metaRes, pre.res, alb.res, mat.res, f.game}, {deltaRes},
            [=](const PassContext& c) {
                const Target* src = tt->get(c.handle(blurRes));
                const Target* mt = keep ? &slot->meta[writeIdx] : tt->get(c.handle(metaRes));
                const Target* t = tt->get(c.handle(deltaRes));
                const Target* pt = pre.target(c);
                const Target* at = alb.target(c);
                const Target* mm = mat.target(c);
                if (!src || !mt || !t || !pt || !at || !mm) return;
                ssgi_ssgi_upsample_params_t v = u;
                for (int i = 0; i < 3; ++i) v.amb[i] = ambient->color[i];
                const bool sky = ambient->sky && ambient->atlas.id != 0;
                v.amb[3] = sky ? 1.0f : 0.0f;
                v.p[3] = ambient->occluded ? 1.0f : 0.0f;
                v.sky[0] = ambient->skyTileX;
                v.sky[1] = ambient->skyTileY;
                v.sky[2] = std::max(ambient->atlasSize, 1.0f);
                v.sky[3] = ambient->rgba8 ? 1.0f : 0.0f;
                v.flash[0] = ambient->flash;
                std::copy(ambient->fog, ambient->fog + 4, v.fog);
                const PassDesc pd = into(*t, "ssgi-upsample");
                draw(pass_list(c, *g), *g, self->pipeline(Prog::Upsample, pd.format), pd,
                     {{VIEW_ssgi_cur_tex, src->texView},
                      {VIEW_ssgi_meta_tex, mt->texView},
                      {VIEW_ssgi_pre_tex, pt->texView},
                      {VIEW_ssgi_alb_tex, at->texView},
                      {VIEW_ssgi_mat_tex, mm->texView},
                      {VIEW_ssgi_scene_tex, scene},
                      {VIEW_ssgi_sky_tex, sky ? ambient->atlas : src->texView}},
                     UB_ssgi_ssgi_upsample_params, &v, sizeof(v));
                ++*drawCalls;
            });
    }
    if (f.keep) {
        slot->last = writeIdx;
        slot->serial = f.serial;
        slot->sceneKey = f.sceneKey;
        slot->originShifts = f.originShifts;
        slot->view = f.view;
        slot->camera = f.camera;
        slot->frames = frames + 1;
    }
    out->valid = true;
    out->delta = deltaRes;
    out->targets = tt;
    out->w = fullW;
    out->h = fullH;
    return declared;
}
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

void Ssgi::draw_apply(gpu::CommandList& list, Gpu& gpu, const SsgiApply& apply, gpu::View delta, float glFlip,
                      const TargetFormat& format, int* drawCalls) {
    if (!apply.valid || !delta.id) return;
    ssgi_ssgi_apply_params_t u{};
    u.cam[3] = glFlip;
    u.sz[0] = float(apply.w);
    u.sz[1] = float(apply.h);
    const ssgi_ssgi_vs_params_t vs{{glFlip, 0.0f, 0.0f, 0.0f}};
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_ssgi_cur_tex] = delta;
    b.samplers[SMP_ssgi_smp] = gpu.sampler(SamplerKind::Nearest);
    for (int i = 0; i < 2; ++i) {
        u.sz[2] = i == 0 ? 1.0f : -1.0f;
        list.set_pipeline(pipeline(i == 0 ? Prog::ApplyAdd : Prog::ApplySubtract, format));
        list.set_bindings(b);
        list.set_uniforms(UB_ssgi_ssgi_vs_params, gpu::Range{&vs, sizeof(vs)});
        list.set_uniforms(UB_ssgi_ssgi_apply_params, gpu::Range{&u, sizeof(u)});
        list.draw(0, 3, 1);
        ++*drawCalls;
    }
}

}  // namespace fa::render
