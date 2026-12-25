// WorldCanvas (fa/scene/world_canvas.h; docs/UI_WORLD.md). A canvas has an image of its own with a mip chain: the
// screen-space items under its entity are blended into level 0, the lower levels are averaged from it while the colour is
// still premultiplied, and every level is copied into the sampled image as straight alpha. All of it happens only when what
// would be drawn changed (canvas_hash). The world draws the image on the canvas's rectangle: as a mesh of the scene
// (render_scene.cpp), or, with WorldCanvas.onTop, as a quad over the picture.

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/scene/world_canvas.h"
#include "renderer_impl.h"

namespace fa {

namespace {

// Frames a canvas of a world that is not being drawn (the editor's other view, a preview) keeps its images.
constexpr std::uint64_t kCanvasKeepFrames = 120;
// The chain stops at the first level with no side over this many texels: farther than that a canvas is a few pixels.
constexpr int kCanvasSmallestLevel = 4;
constexpr int kCurveSegments = 48;

// FNV-1a, 64 bit.
using namespace render;

void mix(std::uint64_t& h, const void* data, std::size_t bytes) {
    const auto* p = static_cast<const unsigned char*>(data);
    for (std::size_t i = 0; i < bytes; ++i) h = (h ^ p[i]) * 0x100000001b3ull;
}

template <class T>
void mix_value(std::uint64_t& h, const T& v) {
    static_assert(std::is_trivially_copyable_v<T>);
    mix(h, &v, sizeof v);
}

void mix_texture(std::uint64_t& h, const TextureAsset* t, bool& always) {
    if (!t) {
        mix_value(h, std::uint32_t(0));
        return;
    }
    mix_value(h, t->gpu_view().id);
    mix_value(h, t->atlasX);
    mix_value(h, t->atlasY);
    always = always || t->live;
}

void mix_list(std::uint64_t& h, const QuadList& list, bool& always) {
    mix_value(h, std::uint64_t(list.items.size()));
    for (const QuadItem& it : list.items) {
        mix_value(h, it.layer);
        mix_value(h, it.secondary);
        mix_value(h, it.block);
        mix_value(h, it.seq);
        mix_value(h, it.firstVert);
        mix_value(h, it.quadCount);
        mix_value(h, it.smp);
        mix_value(h, it.blend);
        mix_value(h, it.clip.x);
        mix_value(h, it.clip.y);
        mix_value(h, it.clip.w);
        mix_value(h, it.clip.h);
        mix_value(h, std::uint8_t(it.lit));
        mix_value(h, std::uint8_t(it.opaque));
        mix_value(h, it.flash);
        mix_value(h, it.fx.emissive);
        mix_value(h, it.fx.layers);
        mix_value(h, it.fx.rim);
        mix_value(h, it.fx.rimUv);
        mix_value(h, it.fxFirst);
        mix_value(h, it.fxTexels);
        mix_texture(h, it.tex, always);
        mix_texture(h, it.normal, always);
        mix_texture(h, it.fx.emissiveMap, always);
        always = always || it.use != nullptr || it.effect != 0 || it.instances > 0;
    }
    if (!list.raw.empty()) mix(h, list.raw.data(), list.raw.size() * sizeof(Vertex2D));
    if (!list.spriteFx.empty()) mix(h, list.spriteFx.data(), list.spriteFx.size() * sizeof(float));
}

int mip_count(int w, int h) {
    int n = 1;
    while (std::max(w >> (n - 1), h >> (n - 1)) > kCanvasSmallestLevel) ++n;
    return n;
}

}  // namespace

namespace render {

std::uint64_t canvas_hash(const Frame& f, unsigned atlasEpoch, bool& always) {
    std::uint64_t h = 0xcbf29ce484222325ull;
    always = !f.views.empty();
    mix_value(h, f.targetW);
    mix_value(h, f.targetH);
    mix_value(h, atlasEpoch);
    mix_list(h, f.screen, always);
    mix_list(h, f.debugScreen, always);
    return h;
}

}  // namespace render

void Renderer::Impl::release_canvas(CanvasImage& ci) {
    gpu::Device& device = gpu.device();
    if (ci.mesh && assets) assets->release_canvas_mesh(*ci.mesh);
    ci.mesh.reset();
    destroy_target(device, ci.draw);
    for (Target& t : ci.half) destroy_target(device, t);
    for (Target& t : ci.mips) destroy_target(device, t);
    ci.half.clear();
    ci.mips.clear();
    if (ci.asset.view.id) device.destroy_view(ci.asset.view);
    if (ci.image.id) device.destroy_image(ci.image);
    ci.asset.view = {};
    ci.asset.image = {};
    ci.image = {};
    ci.w = ci.h = ci.levels = 0;
    ci.drawn = false;
}

void Renderer::Impl::release_canvases() {
    for (auto& [key, ci] : canvases) release_canvas(*ci);
    canvases.clear();
}

// The images and the mesh of `ci` for a canvas of w x h pixels; false when the GPU cannot make them.
bool Renderer::Impl::make_canvas_images(CanvasImage& ci, int w, int h) {
    release_canvas(ci);
    gpu::Device& device = gpu.device();
    ci.w = w;
    ci.h = h;
    ci.levels = mip_count(w, h);

    TargetDesc draw;
    draw.label = "canvas";
    draw.width = w;
    draw.height = h;
    draw.colorFormat = gpu::PixelFormat::Rgba8;
    draw.depthFormat = kSceneDepthFormat;
    ci.draw = make_target(device, draw);
    bool ok = ci.draw.valid(device);
    for (int k = 1; k < ci.levels; ++k) {
        TargetDesc half;
        half.label = "canvas-level";
        half.width = std::max(1, w >> k);
        half.height = std::max(1, h >> k);
        half.colorFormat = gpu::PixelFormat::Rgba8;
        ci.half.push_back(make_target(device, half));
        ok = ok && ci.half.back().valid(device);
    }

    gpu::ImageDesc d;
    d.usage.colorAttachment = true;
    d.width = w;
    d.height = h;
    d.numMipmaps = ci.levels;
    d.pixelFormat = gpu::PixelFormat::Rgba8;
    d.label = "canvas-picture";
    ci.image = device.make_image(d);
    for (int k = 0; k < ci.levels; ++k) {
        gpu::ViewDesc v;
        v.colorAttachment.image = ci.image;
        v.colorAttachment.mipLevel = k;
        v.label = "canvas-picture-level";
        Target t;
        t.colorAtt = device.make_view(v);
        t.w = std::max(1, w >> k);
        t.h = std::max(1, h >> k);
        t.format = {gpu::PixelFormat::Rgba8, gpu::PixelFormat::None, 1};
        ci.mips.push_back(t);
        ok = ok && device.state(t.colorAtt) == gpu::ResourceState::Valid;
    }
    gpu::ViewDesc tv;
    tv.texture.image = ci.image;
    tv.label = "canvas-picture";
    ci.asset.path = "<canvas>";
    ci.asset.enc = TexEncoding::Raw;  // display values, as a picture file holds them
    ci.asset.image = ci.image;
    ci.asset.view = device.make_view(tv);
    ci.asset.width = w;
    ci.asset.height = h;
    ci.asset.live = true;
    ci.asset.bytes = std::size_t(w) * std::size_t(h) * 4 * 4 / 3;
    ok = ok && device.state(ci.image) == gpu::ResourceState::Valid &&
         device.state(ci.asset.view) == gpu::ResourceState::Valid;
    if (!ok) {
        release_canvas(ci);
        return false;
    }
    // Every level starts transparent: a render target or a CameraView that sees the canvas before its first picture is
    // drawn reads that, not what the memory held.
    gpu::CommandList& cl = gpu.commands();
    for (const Target& t : ci.mips) {
        PassDesc p = pass_into(t, "canvas-clear");
        p.colorLoad = gpu::LoadAction::Clear;
        p.clearColor = gpu::Color{0, 0, 0, 0};
        p.colorStore = gpu::StoreAction::Store;
        cl.begin_pass(p);
        cl.end_pass();
    }
    return true;
}

std::vector<CanvasWork> Renderer::Impl::prepare_canvases(World& world) {
    ++canvasSerial;
    std::vector<CanvasWork> work;
    std::int64_t pixels = 0;
    world.each<WorldCanvas>([&](Entity e, WorldCanvas& c) {
        if (!world.active_in_hierarchy(e)) return;
        const Vec2 size = canvas_pixels(c);
        const int w = int(size.x), h = int(size.y);
        if (w <= 0 || h <= 0) return;
        if (pixels + std::int64_t(w) * h > kMaxCanvasPixels) {
            if (canvasBudgetWarned.insert({&world, e.bits()}).second)  // each canvas is named once
                FA_WARN(
                    "render",
                    "The WorldCanvas of '{}' is not drawn: the canvases of a world together hold at most {} pixels. "
                    "Hint: make canvases smaller (WorldCanvas.size) or lower their pixelsPerMetre",
                    world.info(e).name, kMaxCanvasPixels);
            return;
        }
        pixels += std::int64_t(w) * h;
        std::unique_ptr<CanvasImage>& slot = canvases[{&world, e.bits()}];
        if (!slot) slot = std::make_unique<CanvasImage>();
        CanvasImage& ci = *slot;
        ci.seen = canvasSerial;
        if (ci.w != w || ci.h != h) {
            if (ci.failedW == w && ci.failedH == h) return;  // the GPU refused this size: not asked again every frame
            if (!make_canvas_images(ci, w, h)) {
                ci.failedW = w;
                ci.failedH = h;
                return;
            }
        }
        const float radius = canvas_curve_radius(c);
        if (!ci.mesh || ci.meshSize.x != c.size.x || ci.meshSize.y != c.size.y || ci.meshRadius != radius ||
            ci.meshDoubleSided != c.doubleSided) {
            if (ci.mesh) assets->release_canvas_mesh(*ci.mesh);
            ci.mesh = assets->canvas_mesh(c);
            ci.meshSize = c.size;
            ci.meshRadius = radius;
            ci.meshDoubleSided = c.doubleSided;
        }
        if (ci.mesh) work.push_back({e, &ci});
    });
    // The canvases that are gone from this world, or were not seen for a while, give their memory back.
    for (auto it = canvases.begin(); it != canvases.end();) {
        const bool gone = it->first.first == &world && it->second->seen != canvasSerial;
        if (gone || canvasSerial - it->second->seen > kCanvasKeepFrames) {
            release_canvas(*it->second);
            it = canvases.erase(it);
        } else {
            ++it;
        }
    }
    std::unordered_map<std::uint64_t, CanvasSurface> surfaces;
    for (const CanvasWork& cw : work) {
        const WorldCanvas* c = world.get<WorldCanvas>(cw.entity);
        if (c && !c->onTop) surfaces[cw.entity.bits()] = {&cw.image->asset, cw.image->mesh.get()};
    }
    renderScene.set_canvases(&world, std::move(surfaces));
    return work;
}

void Renderer::Impl::add_on_top_canvases(World& world, Frame& fr, const std::vector<CanvasWork>& work) {
    if (!fr.wantWorld) return;
    for (const CanvasWork& cw : work) {
        const WorldCanvas* c = world.get<WorldCanvas>(cw.entity);
        if (!c || !c->onTop || !fr.mask.draws(world, cw.entity) || fr.editor_hidden(cw.entity)) continue;
        const Mat4 model = world.drawn_matrix(cw.entity);
        const Vec2 px = canvas_pixels(*c);
        const int segments = canvas_curve_radius(*c) > 0.0f ? kCurveSegments : 1;
        const Vec3 centre = model.transform_point(canvas_local_point(*c, Vec2{px.x * 0.5f, px.y * 0.5f}));
        // What the farther of two canvases is: the distance to the eye, or along the view of an orthographic camera.
        const float depth = fr.cam.perspective ? length(centre - fr.cam.position)
                                               : dot(centre - fr.cam.position, fr.cam.forward);
        for (int i = 0; i < segments; ++i) {
            const float x0 = px.x * float(i) / float(segments), x1 = px.x * float(i + 1) / float(segments);
            const Vec2 mid{(x0 + x1) * 0.5f, px.y * 0.5f};
            const Vec3 at = model.transform_point(canvas_local_point(*c, mid));
            const Vec3 normal = model.transform_point(canvas_local_point(*c, mid) + canvas_local_normal(*c, mid)) - at;
            const Vec3 toCamera = fr.cam.perspective ? fr.cam.position - at : fr.cam.forward * -1.0f;
            const bool back = dot(normal, toCamera) <= 0.0f;
            if (back && !c->doubleSided) continue;
            float u0 = x0 / px.x, u1 = x1 / px.x;
            if (back) {  // read the right way round from behind
                u0 = 1.0f - u0;
                u1 = 1.0f - u1;
            }
            auto corner = [&](float x, float y, float u, float v) {
                const Vec3 p = model.transform_point(canvas_local_point(*c, Vec2{x, y}));
                Vertex2D q{};
                q.x = p.x;
                q.y = p.y;
                q.z = p.z;
                q.u = u;
                q.v = v;
                q.color = 0xFFFFFFFFu;
                q.mode = float(kModeTextured);
                return q;
            };
            // All the pieces of one canvas share its key: the farther canvas is drawn first.
            fr.debugWorld.begin_item(0, depth, &cw.image->asset, SamplerKind::Linear);
            fr.debugWorld.quad(corner(x0, 0.0f, u0, 0.0f), corner(x0, px.y, u0, 1.0f), corner(x1, px.y, u1, 1.0f),
                               corner(x1, 0.0f, u1, 0.0f));
            fr.debugWorld.end_item();
        }
    }
}

void Renderer::Impl::canvas_blit(const Target& dst, gpu::View src, bool flip, float mode, const char* label) {
    PassDesc p = pass_into(dst, label);
    p.colorLoad = gpu::LoadAction::DontCare;
    p.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(p);
    cl.set_pipeline(gpu.blit_keep_pipeline(p.format));
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    b.views[VIEW_blit_tex] = src;
    b.samplers[SMP_blit_smp] = gpu.sampler(SamplerKind::LinearClamp);
    cl.set_bindings(b);
    blit_blit_vs_params_t u{};
    u.flip[0] = flip ? 1.0f : 0.0f;
    apply_uniforms(cl, UB_blit_blit_vs_params, u);
    blit_blit_fs_params_t fu{};
    fu.encode[1] = mode;
    apply_uniforms(cl, UB_blit_blit_fs_params, fu);
    cl.draw(0, 3, 1);
    cl.end_pass();
}

void Renderer::Impl::draw_canvas(DrawContext& ctx, CanvasImage& ci) {
    hud_into(ctx, ci.draw, nullptr, "canvas", true);
    // The lower levels, each the average of the one above, while the colour is premultiplied.
    const bool gl = gpu.is_gl();  // on GL, flip.x = 1 keeps a render target as it is stored
    for (int k = 1; k < ci.levels; ++k) {
        const Target& from = k == 1 ? ci.draw : ci.half[std::size_t(k - 2)];
        canvas_blit(ci.half[std::size_t(k - 1)], from.texView, gl, 0.0f, "canvas-shrink");
    }
    // Into the sampled image as straight alpha (mode 2), top row first on every backend (no flip).
    for (int k = 0; k < ci.levels; ++k) {
        const Target& from = k == 0 ? ci.draw : ci.half[std::size_t(k - 1)];
        canvas_blit(ci.mips[std::size_t(k)], from.texView, false, 2.0f, "canvas-level");
    }
    ci.drawn = true;
}

void Renderer::Impl::plan_canvas(World& world, Frame& fr, CanvasImage& ci, const CameraInfo& post,
                                 std::vector<std::uint64_t> shows, int index) {
    const JobEnv window = job_env();
    JobEnv env = window;
    env.targetW = env.physW = ci.w;
    env.targetH = env.physH = ci.h;
    env.colorAtt = ci.draw.colorAtt;
    env.depthAtt = ci.draw.depthAtt;
    env.resolveAtt = {};
    env.samples = 1;
    set_job_env(env);
    JobPlan plan;
    plan.name = "canvas:" + std::to_string(index);
    plan.hudOnly = true;
    plan.post = &post;
    plan.shows = std::move(shows);
    hudJob = nullptr;
    plan_job(world, fr, plan);
    DrawContext* ctx = hudJob;
    hudJob = nullptr;
    set_job_env(window);
    if (!ctx) return;
    GraphPass p;
    p.name = plan.name;
    p.sideEffect = true;  // it has no graph outputs: the world samples the canvas's image
    for (const std::uint64_t key : plan.shows)
        if (const auto it = jobImages.find(key); it != jobImages.end()) p.reads.push_back(it->second.shown);
    CanvasImage* image = &ci;
    p.execute = [this, ctx, image](const PassContext&) { draw_canvas(*ctx, *image); };
    graph.add_pass(std::move(p));
}

}  // namespace fa
