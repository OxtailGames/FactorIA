#include "renderer_underwater.h"

#include <algorithm>
#include <cmath>
#include <memory>

#include "fa/core/log.h"

#include "color_space.h"
#include "postprocess.h"
#include "postprocess_resolve.h"
#include "fullscreen_gpu.h"
#include "shader_cache.h"
#include "gpu/sokol_shaders.h"
#include "shaders/underwater.glsl.h"

namespace fa::render {

namespace {

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
bool finite3(const Vec3& v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

constexpr std::size_t kMaxFailed = 16;
// The wobble of the picture at PostProcess.underwaterDistortion 1: a fraction of the picture, summed over two sines (shaders/underwater.glsl).
constexpr float kWobble = 0.0025f;
// The light that comes down from the surface thins by exp(-k * depth) with k = kLightBase + kLightPerDensity * density (per metre).
constexpr float kLightBase = 0.02f;
constexpr float kLightPerDensity = 0.35f;
// The engine clock is wrapped to this many seconds for the shader: every frequency of the wobble is a whole number of turns per period.
constexpr double kWobblePeriod = 64.0;

// The camera's rectangle of the picture in pixels.
struct Rect {
    int x = 0, y = 0, w = 0, h = 0;
    bool whole = true;
};
Rect rect_of(const PostRect& r, int picW, int picH) {
    Rect o;
    o.whole = r.whole(picW, picH);
    o.x = o.whole ? 0 : r.x;
    o.y = o.whole ? 0 : r.y;
    o.w = o.whole ? picW : r.w;
    o.h = o.whole ? picH : r.h;
    return o;
}

// One full-screen triangle with `prog` into the pass `pd`. `tc`, `tp`: the colour and prepass images (the copy binds only the first).
// `fu`: the program's uniform block (null: none). `part`: the rectangle of the destination the pass covers (null: all of it).
// False (nothing drawn) when the target of the pass is gone.
bool draw_fullscreen(gpu::CommandList& list, Underwater& fx, Gpu& gpu, Underwater::Prog prog, const PassDesc& pd,
                     gpu::View tc, gpu::View tp, const void* fu, std::size_t fuSize, const Rect* part) {
    if (!pd.color.id) return false;
    const gpu::Pipeline pipe = fx.pipeline(prog, pd.format);  // made before the pass opens
    list.begin_pass(pd);
    if (part) {
        list.set_viewport(part->x, part->y, part->w, part->h, true);
        list.set_scissor(part->x, part->y, part->w, part->h, true);
    }
    list.set_pipeline(pipe);
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[0] = tc;
    if (prog == Underwater::Prog::Fx) {
        b.views[1] = tp;
        b.samplers[1] = gpu.sampler(SamplerKind::Nearest);
    }
    b.samplers[0] = gpu.sampler(SamplerKind::LinearClamp);
    list.set_bindings(b);
    float flip[4] = {gpu.is_gl() ? 1.0f : 0.0f, 0.0f, 0.0f, 0.0f};
    list.set_uniforms(UB_underwater_underwater_vs_params, gpu::Range{flip, sizeof(flip)});
    if (fu) list.set_uniforms(UB_underwater_underwater_params, gpu::Range{fu, fuSize});
    list.draw(0, 3, 1);
    list.end_pass();
    return true;
}

}  // namespace

float underwater_reach(const CameraGeometry& cam) {
    const float n = std::isfinite(cam.nearPlane) && cam.nearPlane > 0.0f ? cam.nearPlane : 0.1f;
    const float p00 = cam.proj.at(0, 0), p11 = cam.proj.at(1, 1);
    if (!(std::fabs(p00) > 1e-6f) || !(std::fabs(p11) > 1e-6f) || !std::isfinite(p00) || !std::isfinite(p11))
        return 2.0f * n;
    // The corner of the near plane is at (n / P00, n / P11, n) in view space.
    return n * std::sqrt(1.0f + 1.0f / (p00 * p00) + 1.0f / (p11 * p11)) * 1.05f;
}

UnderwaterView detect_underwater(const World& world, const CameraGeometry& cam, WaterCache* cache) {
    UnderwaterView v;
    if (!cam.perspective || !finite3(cam.position) || !world.any<Water>()) return v;
    const std::optional<WaterSample> s = water_sample_at(world, cam.position, cache);
    if (!s || !std::isfinite(s->height)) return v;
    v.water = s->water;
    v.surface = s->height;
    v.depth = s->height - cam.position.y;
    v.reach = underwater_reach(cam);
    if (v.depth > v.reach)
        v.mode = UnderwaterMode::Under;
    else if (v.depth >= -v.reach)
        v.mode = UnderwaterMode::Crossing;
    return v;
}

UnderwaterPlan make_underwater_plan(const World& world, const CameraGeometry& cam, const PostStack* stack, bool linear,
                                    bool allowed, WaterCache* cache) {
    UnderwaterPlan p;
    if (!allowed) return p;
    const UnderwaterView view = detect_underwater(world, cam, cache);
    if (view.mode == UnderwaterMode::None) return p;
    const Water* w = world.get<Water>(view.water);
    if (!w) return p;
    const Mat4& P = cam.proj;
    const float terms[8] = {P.at(0, 0), P.at(1, 1), P.at(2, 0), P.at(2, 1),
                            P.at(3, 0), P.at(3, 1), P.at(2, 3), P.at(3, 3)};
    bool ok = std::fabs(terms[0]) > 1e-12f && std::fabs(terms[1]) > 1e-12f;
    for (int i = 0; i < 8; ++i) {
        ok = ok && std::isfinite(terms[i]);
        p.proj[i] = terms[i];
    }
    const float axes[3] = {cam.right.y, cam.up.y, cam.forward.y};
    for (int i = 0; i < 3; ++i) {
        ok = ok && std::isfinite(axes[i]);
        p.axisY[i] = axes[i];
    }
    if (!ok) return UnderwaterPlan{};
    p.eye[0] = cam.position.x;
    p.eye[1] = cam.position.y;
    p.eye[2] = cam.position.z;
    p.surface = view.surface;
    p.depth = view.depth;
    p.nearPlane = std::clamp(finite_or(cam.nearPlane, 0.1f), 1e-4f, 1e4f);
    const Color c = to_scene(w->underwaterColor, linear);
    p.color[0] = std::clamp(finite_or(c.r, 0.0f), 0.0f, 16.0f);
    p.color[1] = std::clamp(finite_or(c.g, 0.0f), 0.0f, 16.0f);
    p.color[2] = std::clamp(finite_or(c.b, 0.0f), 0.0f, 16.0f);
    p.density = std::clamp(finite_or(w->underwaterFogDensity, 0.08f), 0.0f, 5.0f);
    p.absorption[0] = std::clamp(finite_or(w->absorption.x, 0.0f), 0.0f, 100.0f);
    p.absorption[1] = std::clamp(finite_or(w->absorption.y, 0.0f), 0.0f, 100.0f);
    p.absorption[2] = std::clamp(finite_or(w->absorption.z, 0.0f), 0.0f, 100.0f);
    p.lightK = kLightBase + kLightPerDensity * p.density;
    float distortion = 1.0f;  // a camera with no stack sees the view with the default wobble
    if (stack) {
        if (!stack->has(PostEffect::Underwater)) return UnderwaterPlan{};  // PostProcess.underwaterEnabled = false
        distortion = std::clamp(finite_or(stack->fx.underwaterDistortion, 1.0f), 0.0f, 4.0f);
    }
    p.wobble = kWobble * distortion;
    p.time = float(std::fmod(std::max(world.time(), 0.0), kWobblePeriod) / kWobblePeriod);
    // Nothing to draw: clear water that does not tint, in a still picture.
    const bool tints = p.density > 0.0f || p.absorption[0] > 0.0f || p.absorption[1] > 0.0f || p.absorption[2] > 0.0f;
    if (!tints && !(p.wobble > 0.0f)) return UnderwaterPlan{};
    p.mode = view.mode;
    return p;
}

bool Underwater::ready(Gpu& gpu) {
    if (state_ != 0) return state_ > 0;
    device_ = &gpu.device();
    gpu::Device& dev = *device_;
    shaders_[int(Prog::Fx)] =
        make_shader(dev, gpu::generated_shader_desc(dev, underwater_fx_shader_desc), "underwater_fx");
    shaders_[int(Prog::Copy)] =
        make_shader(dev, gpu::generated_shader_desc(dev, underwater_copy_shader_desc), "underwater_copy");
    bool ok = true;
    for (gpu::Shader sh : shaders_) ok = ok && dev.state(sh) == gpu::ResourceState::Valid;
    if (!ok) {
        for (gpu::Shader& sh : shaders_) {
            if (sh.id) dev.destroy_shader(sh);
            sh = {};
        }
        state_ = -1;
        FA_ERROR("render",
                 "The underwater view is unavailable: its shaders failed to compile for this graphics backend "
                 "(see the sokol log lines above). A camera under water sees the plain picture. Hint: update "
                 "the graphics driver (Mesa: try LIBGL_ALWAYS_SOFTWARE=1).");
        return false;
    }
    state_ = 1;
    return true;
}

gpu::Pipeline Underwater::pipeline(Prog prog, const TargetFormat& format) {
    for (const PipelineEntry& e : pipelines_)
        if (e.prog == prog && e.format == format) return e.pipeline;
    if (state_ <= 0 || !device_) return {};
    const char* label = prog == Prog::Fx ? "underwater-fx" : "underwater-copy";
    // `pos`, location 0 in every program.
    const gpu::Pipeline p = make_triangle_pipeline(*device_, shaders_[int(prog)], format, label);
    if (device_->state(p) != gpu::ResourceState::Valid) FA_ERROR("render", "failed to create pipeline '{}'", label);
    pipelines_.push_back({prog, format, p});
    return p;
}

void Underwater::forget_targets() {
    failed_.clear();
    probed_.clear();
    warnedTargets_ = false;
}

void Underwater::release() {
    if (device_) {
        for (PipelineEntry& e : pipelines_)
            if (e.pipeline.id) device_->destroy_pipeline(e.pipeline);
        for (gpu::Shader& sh : shaders_)
            if (sh.id) device_->destroy_shader(sh);
    }
    pipelines_.clear();
    for (gpu::Shader& sh : shaders_) sh = {};
    state_ = 0;
    failed_.clear();
    probed_.clear();
    warnedTargets_ = false;
    device_ = nullptr;
}

// The pass callbacks capture the uniform block by value, which is alignas(16): MSVC warns (C4324, an error under /WX) that each closure is
// padded, which is what alignas asks for.
#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4324)
#endif
int Underwater::add_passes(FrameGraph& graph, TransientTargets& targets, Gpu& gpu, const UnderwaterPlan& plan,
                           const PostRect& rectIn, int picW, int picH, ResourceId game, gpu::View srcTex,
                           const BloomTarget& dst, const PrepassRef& prepass, int* drawCalls, const std::string& job) {
    if (!plan.any() || !prepass.valid()) return 0;
    const Rect rect = rect_of(rectIn, picW, picH);
    if (rect.w < 1 || rect.h < 1) return 0;
    if (!ready(gpu)) return 0;
    const gpu::PixelFormat fmt = gpu.scene_format();
    const int rw = rect.w, rh = rect.h;
    const std::uint64_t shapeKey = (std::uint64_t(rw) << 40) ^ (std::uint64_t(rh) << 16) ^ std::uint64_t(fmt);

    // The scratch image of the picture's format. Make sure the GPU can have it, so a failure is one warning here and not a pass that cannot run
    // halfway through the frame. The pool keeps what it made.
    TransientDesc sd;
    sd.width = rw;
    sd.height = rh;
    sd.format = TargetFormat{fmt, gpu::PixelFormat::None, 1};
    sd.label = job + "/underwater-scratch";
    if (std::find(failed_.begin(), failed_.end(), shapeKey) != failed_.end()) return 0;
    if (std::find(probed_.begin(), probed_.end(), shapeKey) == probed_.end()) {  // once per shape, not every frame
        const std::uint64_t h = targets.pool.acquire(sd);
        if (h == 0) {
            if (failed_.size() >= kMaxFailed) failed_.erase(failed_.begin());
            failed_.push_back(shapeKey);
            if (!warnedTargets_) {
                warnedTargets_ = true;
                FA_ERROR("render",
                         "The underwater view: cannot create the intermediate image for a {}x{} camera; it is skipped. "
                         "Hint: lower the render scale.",
                         rw, rh);
            }
            return 0;
        }
        targets.pool.release(h);
        if (probed_.size() >= kMaxFailed) probed_.erase(probed_.begin());
        probed_.push_back(shapeKey);
    }

    const ResourceId scratch = graph.create_transient(sd);
    int declared = 0;
    TransientTargets* tt = &targets;
    auto add = [&](const char* name, std::vector<ResourceId> reads, std::vector<ResourceId> writes, auto&& fn) {
        GraphPass gp;
        gp.name = job + "/" + name;
        gp.reads = std::move(reads);
        gp.writes = std::move(writes);
        gp.execute = std::forward<decltype(fn)>(fn);
        graph.add_pass(std::move(gp));
        ++declared;
    };
    Gpu* g = &gpu;
    Underwater* self = this;
    const ResourceId pre = prepass.res;
    const PrepassRef prepassRef = prepass;
    const PostRectUv ruv = post_rect_uv(rectIn, picW, picH);

    underwater_underwater_params_t u{};
    u.a[0] = gpu.is_gl() ? 1.0f : 0.0f;
    u.a[1] = float(rw);
    u.a[2] = float(rh);
    u.a[3] = plan.nearPlane;
    u.rc[0] = ruv.x;
    u.rc[1] = ruv.y;
    u.rc[2] = ruv.w;
    u.rc[3] = ruv.h;
    for (int i = 0; i < 4; ++i) u.pa[i] = plan.proj[i];
    for (int i = 0; i < 4; ++i) u.pb[i] = plan.proj[4 + i];
    for (int i = 0; i < 3; ++i) u.eye[i] = plan.eye[i];
    u.eye[3] = plan.surface;
    for (int i = 0; i < 3; ++i) u.ax[i] = plan.axisY[i];
    u.ax[3] = plan.wobble;
    for (int i = 0; i < 3; ++i) u.col[i] = plan.color[i];
    u.col[3] = plan.density;
    for (int i = 0; i < 3; ++i) u.ab[i] = plan.absorption[i];
    u.ab[3] = plan.lightK;
    u.t[0] = plan.time;

    const TargetFormat dstFormat{fmt, gpu::PixelFormat::None, dst.samples};
    auto scratchReady = std::make_shared<bool>(false);  // the copy runs only after an fx pass that did

    add("underwater-fx", {game, pre}, {scratch}, [=](const PassContext& c) {
        const Target* pt = prepassRef.target(c);
        const Target* st = tt->get(c.handle(scratch));
        if (!pt || !st || !srcTex.id) return;
        PassDesc pd = pass_into(*st, "underwater-fx");
        pd.colorLoad = gpu::LoadAction::DontCare;  // every texel is drawn
        if (!draw_fullscreen(pass_list(c, *g), *self, *g, Prog::Fx, pd, srcTex, pt->texView, &u, sizeof(u), nullptr))
            return;
        *scratchReady = true;
        ++*drawCalls;
    });
    add("underwater-copy", {scratch, game}, {game}, [=](const PassContext& c) {
        if (!*scratchReady) return;
        const Target* st = tt->get(c.handle(scratch));
        if (!st) return;
        PassDesc pd;
        pd.label = "underwater-copy";
        pd.color = dst.att;
        pd.resolve = dst.resolve;  // id 0 when the pass does not resolve
        pd.format = dstFormat;
        pd.colorLoad = rect.whole && dst.samples <= 1 ? gpu::LoadAction::DontCare : gpu::LoadAction::Load;
        pd.colorStore = gpu::StoreAction::Store;
        if (draw_fullscreen(pass_list(c, *g), *self, *g, Prog::Copy, pd, st->texView, gpu::View{}, nullptr, 0,
                            rect.whole ? nullptr : &rect))
            ++*drawCalls;
    });
    return declared;
}
#if defined(_MSC_VER)
#pragma warning(pop)
#endif

}  // namespace fa::render
