// Renderer: the display screens (render.screen, fa/render/screen.h, docs/rendering/RENDERING_SCREENS.md). The last pass of the frame: one
// output-size pass reads the finished picture and writes what a CRT, an LCD, a composite signal or a VHS tape would show. The frame graph declares it
// at the end of finish_output (renderer_draw.cpp); this file makes its images and draws its passes.
#include <algorithm>
#include <cmath>

#include "fullscreen_gpu.h"
#include "renderer_impl.h"
#include "shaders/screen.glsl.h"

namespace fa {

// An image of the pass: `w` x `h`, `format`, no depth. False when the GPU cannot make it (nothing is logged here).
bool Renderer::Impl::ensure_screen_target(Target& t, const char* label, int w, int h, gpu::PixelFormat format) {
    if (t.color.id && (t.w != w || t.h != h || t.format.color != format)) destroy_target(gpu.device(), t);
    if (t.color.id) return true;
    TargetDesc d;
    d.label = label;
    d.width = w;
    d.height = h;
    d.colorFormat = format;
    d.depthFormat = gpu::PixelFormat::None;
    t = make_target(gpu.device(), d);
    if (!t.valid(gpu.device())) {
        destroy_target(gpu.device(), t);
        return false;
    }
    return true;
}

void Renderer::Impl::free_screen_targets() {
    if (gpu.has_device()) {
        destroy_target(gpu.device(), screenTarget);
        destroy_target(gpu.device(), screenHist[0]);
        destroy_target(gpu.device(), screenHist[1]);
    }
    screenActive = false;
    screenHistValid = false;
}

bool Renderer::Impl::screen_prepare(const Target& src, bool placed) {
    const render::LowResSettings* low = lowActive ? &lowRes : nullptr;
    screenLayout = render::screen_layout(screen.mode, low, placed, physW, physH, targetW, targetH);
    const render::ScreenLayout& L = screenLayout;
    bool ok = ensure_screen_target(screenTarget, "screen", L.outW, L.outH, gpu.display_format());
    const bool wantHist = ok && render::screen_persistence(screen) > 0.0f;
    if (wantHist) {
        // The history has the size and the format of the picture it keeps: another size starts the history over.
        if (screenHist[0].w != src.w || screenHist[0].h != src.h || screenHist[0].format.color != src.format.color)
            screenHistValid = false;
        ok = ensure_screen_target(screenHist[0], "screen-history-0", src.w, src.h, src.format.color) &&
             ensure_screen_target(screenHist[1], "screen-history-1", src.w, src.h, src.format.color);
    } else {
        if (gpu.has_device()) {
            destroy_target(gpu.device(), screenHist[0]);
            destroy_target(gpu.device(), screenHist[1]);
        }
        screenHistValid = false;
    }
    if (!ok) {
        FA_ERROR("render",
                 "render.screen: cannot create the {}x{} images the \"{}\" screen draws into; the picture is shown without the screen. Hint: "
                 "lower the window size, or set render.screen.mode to \"none\"",
                 L.outW, L.outH, render::screen_mode_name(screen.mode));
        screenBroken = true;  // said once: the screen stays off until the next set_screen
        free_screen_targets();
        return false;
    }
    return true;
}

namespace {
void set_vec4(float (&v)[4], float x, float y = 0, float z = 0, float w = 0) {
    v[0] = x;
    v[1] = y;
    v[2] = z;
    v[3] = w;
}
}  // namespace

// CRT persistence and LCD ghosting: this frame's picture blended with the last one, 1:1 with the source. The CRT keeps the brighter of the
// picture and the decayed last one (phosphor light fades, it does not average); the LCD mixes (a slow pixel moves part of the way).
void Renderer::Impl::screen_history_pass(const Target& src, int now, const PassContext& c) {
    Target& dst = screenHist[now];
    const Target& old = screenHist[now ^ 1];
    PassDesc p = pass_into(dst, "screen-history");
    p.colorLoad = gpu::LoadAction::DontCare;  // every pixel is drawn
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& list = pass_list(c, gpu);
    list.begin_pass(p);
    list.set_pipeline(gpu.screen_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_screen_tex] = src.texView;
    b.views[VIEW_screen_hist] = screenHistValid ? old.texView : src.texView;
    b.samplers[SMP_screen_smp] = gpu.sampler(SamplerKind::Linear);
    list.set_bindings(b);
    screen_screen_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    list.set_uniforms(UB_screen_screen_vs_params, gpu::Range{&vu, sizeof(vu)});
    screen_screen_params_t u{};
    set_vec4(u.a, 9.0f, 0.0f, 0.0f, vu.flip[0]);
    set_vec4(u.m0, std::clamp(render::screen_persistence(screen), 0.0f, render::kScreenMaxPersistence),
             screen.mode == render::ScreenMode::Lcd ? 1.0f : 0.0f, screenHistValid ? 1.0f : 0.0f);
    list.set_uniforms(UB_screen_screen_params, gpu::Range{&u, sizeof(u)});
    list.draw(0, 3, 1);
    list.end_pass();
    ++stats.drawCalls;
    screenHistValid = true;
}

// The screen itself: reads `src` (the finished picture, or its history blend) and writes screenTarget, display values, the colour filter included.
void Renderer::Impl::screen_pass(const Target& src, int filter, const PassContext& c) {
    const render::ScreenLayout& L = screenLayout;
    PassDesc p = pass_into(screenTarget, "screen");
    p.colorLoad = gpu::LoadAction::Clear;  // the bars around a placed low-resolution picture, the black outside a tube
    p.clearColor = {0, 0, 0, 1};
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& list = pass_list(c, gpu);
    list.begin_pass(p);
    list.set_pipeline(gpu.screen_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_screen_tex] = src.texView;
    b.views[VIEW_screen_hist] = src.texView;  // only the history pass reads it
    b.samplers[SMP_screen_smp] = gpu.sampler(SamplerKind::Linear);
    list.set_bindings(b);
    screen_screen_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    list.set_uniforms(UB_screen_screen_vs_params, gpu::Range{&vu, sizeof(vu)});
    // A linear scene that no final pass converted still holds linear light; every other picture holds display values.
    const bool linearSrc = gpu.linear() && !finalEncoded;
    screen_screen_params_t u{};
    set_vec4(u.a, float(int(screen.mode)), linearSrc ? 1.0f : 0.0f, float(filter), vu.flip[0]);
    set_vec4(u.g, L.grid[0], L.grid[1], float(L.outW), float(L.outH));
    set_vec4(u.r, L.rect[0], L.rect[1], L.rect[2], L.rect[3]);
    set_vec4(u.s, L.origin[0], L.origin[1], float(screenFrame), L.snap ? 1.0f : 0.0f);
    switch (screen.mode) {
        case render::ScreenMode::Crt:
            set_vec4(u.m0, screen.crt.scanlines, screen.crt.maskStrength, screen.crt.curvature, screen.crt.bloom);
            set_vec4(u.m1, screen.crt.vignette, float(int(screen.crt.mask)));
            break;
        case render::ScreenMode::Lcd:
            set_vec4(u.m0, screen.lcd.gridStrength);
            set_vec4(u.m1, L.cellPx);
            set_vec4(u.m2, screen.lcd.tint[0], screen.lcd.tint[1], screen.lcd.tint[2]);
            break;
        case render::ScreenMode::Composite:
            set_vec4(u.m0, screen.composite.artefacts, screen.composite.standard == render::CompositeStandard::Pal ? 1.0f : 0.0f);
            break;
        case render::ScreenMode::Vhs:
            set_vec4(u.m0, screen.vhs.tracking, screen.vhs.noise, screen.vhs.chromaShift, screen.vhs.wobble);
            break;
        case render::ScreenMode::None: break;
    }
    list.set_uniforms(UB_screen_screen_params, gpu::Range{&u, sizeof(u)});
    list.draw(0, 3, 1);
    list.end_pass();
    ++stats.drawCalls;
    // What the window and the captures get is display values within white, whatever the scene was.
    screenActive = true;
    finalEncoded = true;
    frameAboveWhite = false;
}

}  // namespace fa
