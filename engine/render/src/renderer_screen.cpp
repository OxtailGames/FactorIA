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

// The text screen's picture of one texel per cell: it follows the size of the output, so a resize, a low-resolution change or a dynamic-resolution step frees it.
void Renderer::Impl::free_text_cells() {
    if (gpu.has_device()) destroy_target(gpu.device(), textCells);
    textPalView = {};
    textPalSize = textPalCols = 0;
    textGrid = render::TextGrid{};
}

// The glyph atlas does not depend on any size of the picture (it depends on the font, the charset, the edges and the cell): it is kept across
// resizes and freed only when the mode or what the atlas is made from changes, when the screen cannot be made, and at shutdown.
void Renderer::Impl::free_text_resources() {
    free_text_cells();
    if (gpu.has_device()) {
        if (textAtlasView.id) gpu.device().destroy_view(textAtlasView);
        if (textAtlasImage.id) gpu.device().destroy_image(textAtlasImage);
    }
    textAtlasView = {};
    textAtlasImage = {};
    textAtlas = render::TextAtlas{};
}

// The history images (CRT persistence, LCD ghosting): they hold the picture the screen reads, at the render size.
void Renderer::Impl::free_screen_history() {
    if (gpu.has_device()) {
        destroy_target(gpu.device(), screenHist[0]);
        destroy_target(gpu.device(), screenHist[1]);
    }
    screenHistValid = false;
}

// The images that follow the size of the picture (a create_targets frees them: the next frame with the screen on makes them again; a step of
// the dynamic resolution frees only the history).
void Renderer::Impl::free_screen_targets() {
    if (gpu.has_device()) destroy_target(gpu.device(), screenTarget);
    free_screen_history();
    free_text_cells();
    screenActive = false;
}

// Everything the screen made, the glyph atlas included.
void Renderer::Impl::free_screen_all() {
    free_screen_targets();
    free_text_resources();
}

// The text screen's images for the layout `L`: the glyph atlas (made again only when the font, the charset, the edges or the cell size changed),
// the picture of one texel per cell, and the palette's table. The palette is asked every frame: the cache releases a table nobody asked for.
bool Renderer::Impl::text_reserve(const render::ScreenLayout& L) {
    const render::TextScreenSettings& t = screen.text;
    const render::TextCell cell = render::text_cell_of(t);
    textGrid = render::text_grid(L.outW, L.outH, cell.w, cell.h);
    if (!textAtlas.same_as(t, cell) || !textAtlasView.id) {
        if (gpu.has_device()) {
            if (textAtlasView.id) gpu.device().destroy_view(textAtlasView);
            if (textAtlasImage.id) gpu.device().destroy_image(textAtlasImage);
        }
        textAtlasView = {};
        textAtlasImage = {};
        Result<render::TextAtlas> made = render::build_text_atlas(t);
        if (!made) {
            // The error names the font or the charset and says how to fix it; the "cannot create the images" line would be false here.
            FA_ERROR("render", "{}; the picture is shown without the screen", made.error().to_string());
            textAtlasFailed = true;
            return false;
        }
        ++textAtlasBuilds;
        textAtlas = std::move(made.value());
        gpu::ImageDesc d;
        d.width = textAtlas.width;
        d.height = textAtlas.height;
        d.pixelFormat = gpu::PixelFormat::Rgba8;
        d.data.mipLevels[0] = gpu::Range{textAtlas.rgba.data(), textAtlas.rgba.size()};
        d.label = "screen-text-atlas";
        textAtlasImage = gpu.device().make_image(d);
        if (gpu.device().state(textAtlasImage) == gpu::ResourceState::Valid) {
            gpu::ViewDesc vd;
            vd.texture.image = textAtlasImage;
            vd.label = "screen-text-atlas";
            textAtlasView = gpu.device().make_view(vd);
        }
        if (!textAtlasView.id) {
            if (textAtlasImage.id) gpu.device().destroy_image(textAtlasImage);
            textAtlasImage = {};
            textAtlas = render::TextAtlas{};
            return false;
        }
        // The pixels are on the GPU; what the atlas keeps is what it was made from.
        textAtlas.rgba.clear();
        textAtlas.rgba.shrink_to_fit();
    }
    if (!ensure_screen_target(textCells, "screen-cells", textGrid.cols, textGrid.rows, gpu::PixelFormat::Rgba8))
        return false;
    textPalView = {};
    if (t.colors == render::TextColors::Palette) {
        const PaletteAsset* pal = assets->palette(
            t.palette);  // logged once by the cache when it cannot be loaded: the glyphs take the cell's colour
        if (pal && pal->view.id != 0) {
            textPalView = pal->view;
            textPalSize = pal->size;
            textPalCols = pal->cols;
        } else if (!textPalWarned) {
            textPalWarned = true;
            FA_ERROR("render",
                     "render.screen.text.palette \"{}\" cannot be loaded (the line above says why); the glyphs take "
                     "the colour of their cell. Hint: "
                     "name a built-in palette (1bit, handheld4, grey4, grey8, pc16, rgb332, websafe216) or a .pal, "
                     ".gpl, .hex or .png file of the project",
                     t.palette);
        }
    }
    return true;
}

// The images of the screen pass that do not depend on the picture, made before the cameras are built: they hand the colour filter to the screen
// pass, so a screen that cannot be made has to be known by then (the filter stays with the cameras and the picture is drawn without the screen).
bool Renderer::Impl::screen_reserve() {
    const render::LowResSettings* low = lowActive ? &lowRes : nullptr;
    const render::ScreenLayout L = render::screen_layout(screen.mode, low, false, physW, physH, targetW, targetH);
    textAtlasFailed = false;
    const bool ok = !screenFailImages &&
                    ensure_screen_target(screenTarget, "screen", L.outW, L.outH, gpu.display_format()) &&
                    (screen.mode != render::ScreenMode::Text || text_reserve(L));
    if (ok) return true;
    if (!textAtlasFailed)
        FA_ERROR("render",
                 "render.screen: cannot create the {}x{} images the \"{}\" screen draws into; the picture is shown "
                 "without the screen. Hint: "
                 "lower the window size, or set render.screen.mode to \"none\"",
                 L.outW, L.outH, render::screen_mode_name(screen.mode));
    screenBroken = true;  // said once: the screen stays off until the next set_screen
    free_screen_all();
    return false;
}

bool Renderer::Impl::screen_prepare(const Target& src, bool placed) {
    const render::LowResSettings* low = lowActive ? &lowRes : nullptr;
    screenLayout = render::screen_layout(screen.mode, low, placed, physW, physH, targetW, targetH);
    const render::ScreenLayout& L = screenLayout;
    // The images are those screen_reserve made (render() calls it first); a size that changed since asks again here.
    textAtlasFailed = false;
    bool ok = !screenFailImages && !screenFailPrepare &&
              ensure_screen_target(screenTarget, "screen", L.outW, L.outH, gpu.display_format()) &&
              (screen.mode != render::ScreenMode::Text || text_reserve(L));
    if (!ok) {
        if (!textAtlasFailed)
            FA_ERROR("render",
                     "render.screen: cannot create the {}x{} images the \"{}\" screen draws into; the picture is "
                     "shown without the screen. Hint: "
                     "lower the window size, or set render.screen.mode to \"none\"",
                     L.outW, L.outH, render::screen_mode_name(screen.mode));
        screenBroken = true;  // said once: the screen stays off until the next set_screen
        free_screen_all();
        return false;
    }
    if (render::screen_persistence(screen) > 0.0f && !screenHistFailed) {
        // The history has the size and the format of the picture it keeps: another size starts the history over.
        if (screenHist[0].w != src.w || screenHist[0].h != src.h || screenHist[0].format.color != src.format.color)
            screenHistValid = false;
        if (!(ensure_screen_target(screenHist[0], "screen-history-0", src.w, src.h, src.format.color) &&
              ensure_screen_target(screenHist[1], "screen-history-1", src.w, src.h, src.format.color))) {
            // Without its history the screen still draws: no persistence or ghosting (said once).
            FA_ERROR("render",
                     "render.screen: cannot create the {}x{} images the \"{}\" screen keeps the last picture in; it is "
                     "shown without "
                     "persistence. Hint: lower the window size",
                     src.w, src.h, render::screen_mode_name(screen.mode));
            screenHistFailed = true;
        }
    }
    if (render::screen_persistence(screen) <= 0.0f || screenHistFailed) {
        if (gpu.has_device()) {
            destroy_target(gpu.device(), screenHist[0]);
            destroy_target(gpu.device(), screenHist[1]);
        }
        screenHistValid = false;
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
// Every view the program declares gets one (a view left empty is an error on some backends): the pictures a pass does not read are `src`.
void fill_views(gpu::Bindings& b, const gpu::View& src) {
    b.views[VIEW_screen_tex] = src;
    b.views[VIEW_screen_hist] = src;
    b.views[VIEW_screen_cells] = src;
    b.views[VIEW_screen_atlas] = src;
    b.views[VIEW_screen_pal] = src;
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
    fill_views(b, src.texView);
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

// The text screen's first pass: the picture reduced to one texel per cell (the mean display colour under the cell), `textGrid.cols` x `rows` texels.
void Renderer::Impl::screen_cells_pass(const Target& src, const PassContext& c) {
    const render::ScreenLayout& L = screenLayout;
    PassDesc p = pass_into(textCells, "screen-cells");
    p.colorLoad = gpu::LoadAction::DontCare;  // every texel is drawn
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& list = pass_list(c, gpu);
    list.begin_pass(p);
    list.set_pipeline(gpu.screen_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    fill_views(b, src.texView);
    b.samplers[SMP_screen_smp] = gpu.sampler(SamplerKind::Linear);
    list.set_bindings(b);
    screen_screen_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    list.set_uniforms(UB_screen_screen_vs_params, gpu::Range{&vu, sizeof(vu)});
    screen_screen_params_t u{};
    set_vec4(u.a, 8.0f, gpu.linear() && !finalEncoded ? 1.0f : 0.0f, 0.0f, vu.flip[0]);
    set_vec4(u.g, float(textGrid.cols), float(textGrid.rows), float(L.outW), float(L.outH));
    set_vec4(u.r, L.rect[0], L.rect[1], L.rect[2], L.rect[3]);
    set_vec4(u.m1, float(textGrid.cellW), float(textGrid.cellH), float(textGrid.cols), float(textGrid.rows));
    list.set_uniforms(UB_screen_screen_params, gpu::Range{&u, sizeof(u)});
    list.draw(0, 3, 1);
    list.end_pass();
    ++stats.drawCalls;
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
    fill_views(b, src.texView);  // the history pass reads hist; the text screen reads cells, atlas and pal
    if (screen.mode == render::ScreenMode::Text) {
        b.views[VIEW_screen_cells] = textCells.texView;
        b.views[VIEW_screen_atlas] = textAtlasView;
        if (textPalView.id) b.views[VIEW_screen_pal] = textPalView;
    }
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
            set_vec4(u.m0, screen.composite.artefacts,
                     screen.composite.standard == render::CompositeStandard::Pal ? 1.0f : 0.0f);
            break;
        case render::ScreenMode::Vhs:
            set_vec4(u.m0, screen.vhs.tracking, screen.vhs.noise, screen.vhs.chromaShift, screen.vhs.wobble);
            break;
        case render::ScreenMode::Text: {
            const render::TextScreenSettings& t = screen.text;
            set_vec4(u.g, float(textGrid.cols), float(textGrid.rows), float(L.outW), float(L.outH));
            set_vec4(u.m0, float(textAtlas.glyphs), t.edges ? 1.0f : 0.0f, render::kTextEdgeThreshold);
            set_vec4(u.m1, float(textGrid.cellW), float(textGrid.cellH), float(textGrid.cols), float(textGrid.rows));
            set_vec4(u.m2, t.foreground[0], t.foreground[1], t.foreground[2],
                     t.background == render::TextBackground::Cell ? render::kTextCellBackground : 0.0f);
            const float colors = t.colors == render::TextColors::Mono                        ? 1.0f
                                 : t.colors == render::TextColors::Palette && textPalView.id ? 2.0f
                                                                                             : 0.0f;
            set_vec4(u.m3, float(textPalSize), float(textPalCols), colors, float(textAtlas.perRow));
            break;
        }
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
