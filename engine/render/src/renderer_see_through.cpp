// Seeing the real world through the eyes' pictures (renderer_see_through.h).
#include "renderer_impl.h"

#include "color_space.h"
#include "shader_cache.h"

#include "shaders/passthrough.glsl.h"

#include "fa/core/log.h"
#include "fa/scene/real_world.h"

#include <algorithm>
#include <cstring>

namespace fa::render {

namespace {

constexpr int kDoubleSided = 1, kMirroredSide = 2;  // variants of the surface pipeline

gpu::Bindings fullscreen(Gpu& gpu) {
    gpu::Bindings b;
    b.vertexBuffers[0] = gpu.fullscreen_triangle();
    return b;
}

}  // namespace

bool SeeThroughFx::ready(gpu::Device& device, Prog prog) {
    int& state = state_[std::size_t(prog)];
    if (state != 0) return state > 0;
    gpu::Shader s;
    switch (prog) {
        case Prog::Alpha:
            s = make_shader(device, gpu::generated_shader_desc(device, pt_alpha_shader_desc), "see_through_alpha");
            break;
        case Prog::Surface: {
            gpu::ShaderDesc sd = gpu::generated_shader_desc(device, pt_surface_shader_desc);
            s = make_shader(device, sd, "see_through_surface");
            break;
        }
        case Prog::Compose:
            s = make_shader(device, gpu::generated_shader_desc(device, pt_compose_shader_desc), "see_through_compose");
            break;
        case Prog::Depth:
            s = make_shader(device, gpu::generated_shader_desc(device, pt_depth_shader_desc), "see_through_depth");
            break;
        case Prog::Unpack:
            s = make_shader(device, gpu::generated_shader_desc(device, pt_unpack_shader_desc), "see_through_unpack");
            break;
        case Prog::Real:
        default: s = make_shader(device, gpu::generated_shader_desc(device, pt_real_shader_desc), "see_through_real");
    }
    if (device.state(s) != gpu::ResourceState::Valid) {
        if (s.id) device.destroy_shader(s);
        state = -1;
        FA_ERROR("render",
                 "Seeing the real world is unavailable: a shader of it failed to compile for this graphics backend "
                 "(see the log lines above). The eyes show the scene alone. Hint: update the graphics driver.");
        return false;
    }
    shaders_[std::size_t(prog)] = s;
    state = 1;
    return true;
}

gpu::Pipeline SeeThroughFx::pipeline(gpu::Device& device, Prog prog, const TargetFormat& format, int variant) {
    if (!ready(device, prog)) return {};
    for (const Entry& e : pipelines_)
        if (e.prog == prog && e.variant == variant && e.format == format) return e.pipeline;
    gpu::PipelineDesc d;
    d.shader = shaders_[std::size_t(prog)];
    d.depth.pixelFormat = format.depth;
    d.depth.compare = gpu::CompareFunc::Always;
    d.depth.writeEnabled = false;
    d.colors[0].pixelFormat = format.color;
    d.sampleCount = format.samples;
    d.faceWinding = gpu::FaceWinding::Ccw;
    d.layout.attrs[0].format = gpu::VertexFormat::Float2;
    switch (prog) {
        case Prog::Alpha:
            d.depth.compare = gpu::CompareFunc::Greater;
            d.colors[0].writeMask = gpu::ColorMask::A;
            d.label = "see-through-alpha";
            break;
        case Prog::Surface:
            d.layout.buffers[0].stride = static_cast<int>(sizeof(MeshVertex));
            d.layout.attrs[ATTR_pt_surface_pos].format = gpu::VertexFormat::Float3;
            d.layout.attrs[ATTR_pt_surface_pos].offset = 0;
            d.layout.attrs[ATTR_pt_surface_normal].format = gpu::VertexFormat::Float3;
            d.layout.attrs[ATTR_pt_surface_normal].offset = 12;
            d.indexType = gpu::IndexType::Uint32;
            d.depth.compare = gpu::CompareFunc::LessEqual;
            d.depth.writeEnabled = true;
            d.cullMode = (variant & kDoubleSided) ? gpu::CullMode::None : gpu::CullMode::Back;
            if (variant & kMirroredSide) d.faceWinding = gpu::FaceWinding::Cw;
            d.label = "see-through-surface";
            break;
        case Prog::Compose: d.label = "see-through-compose"; break;
        case Prog::Unpack: d.label = "see-through-unpack"; break;
        case Prog::Depth: {
            d.depth.compare = gpu::CompareFunc::Less;
            d.depth.writeEnabled = true;
            gpu::BlendState& blend = d.colors[0].blend;
            blend.enabled = true;
            blend.srcFactorRgb = blend.srcFactorAlpha = gpu::BlendFactor::Zero;
            blend.dstFactorRgb = blend.dstFactorAlpha = gpu::BlendFactor::OneMinusSrcAlpha;
            d.label = "see-through-depth";
            break;
        }
        case Prog::Real:
        default: d.label = "see-through-real"; break;
    }
    const gpu::Pipeline p = device.make_pipeline(d);
    if (device.state(p) != gpu::ResourceState::Valid) FA_ERROR("render", "failed to create pipeline '{}'", d.label);
    pipelines_.push_back({prog, format, variant, p});
    return p;
}

void SeeThroughFx::cover(Gpu& gpu, const TargetFormat& format) {
    const gpu::Pipeline p = pipeline(gpu.device(), Prog::Alpha, format, 0);
    if (!p.id) return;
    gpu::CommandList& cl = gpu.commands();
    cl.set_pipeline(p);
    cl.set_bindings(fullscreen(gpu));
    cl.draw(0, 3, 1);
}

void SeeThroughFx::surface(Gpu& gpu, const TargetFormat& format, const SubMesh& part, bool mirrored,
                           const SeeThroughSurface& s, const void* shadowBlock, std::size_t shadowBytes,
                           gpu::View shadowAtlas) {
    if (!part.vb.id || !part.ib.id || part.indexCount <= 0 || shadowBytes != sizeof(pt_fa_shadows_t)) return;
    const int variant = (part.doubleSided ? kDoubleSided : 0) | (mirrored ? kMirroredSide : 0);
    const gpu::Pipeline p = pipeline(gpu.device(), Prog::Surface, format, variant);
    if (!p.id) return;
    gpu::CommandList& cl = gpu.commands();
    cl.set_pipeline(p);
    gpu::Bindings b;
    b.vertexBuffers[0] = part.vb;
    b.indexBuffer = part.ib;
    b.indexBufferOffset = part.ibOffset;
    b.views[VIEW_pt_fa_shadow_tex] = shadowAtlas;
    b.samplers[SMP_pt_smp_pt] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    pt_surf_vs_params_t vu{};
    const Mat4 mvp = s.viewProj * s.model;
    std::memcpy(vu.mvp, mvp.m, sizeof(vu.mvp));
    std::memcpy(vu.model, s.model.m, sizeof(vu.model));
    cl.set_uniforms(UB_pt_surf_vs_params, gpu::Range{&vu, sizeof(vu)});
    pt_surf_fs_params_t fu{};
    fu.mode[0] = s.shadows >= 0.0f ? 1.0f : 0.0f;
    fu.mode[1] = std::clamp(s.shadows, 0.0f, 1.0f);
    fu.sun[0] = s.toSun.x;
    fu.sun[1] = s.toSun.y;
    fu.sun[2] = s.toSun.z;
    fu.sun[3] = s.sun ? 1.0f : 0.0f;
    cl.set_uniforms(UB_pt_surf_fs_params, gpu::Range{&fu, sizeof(fu)});
    cl.set_uniforms(UB_pt_fa_shadows, gpu::Range{shadowBlock, shadowBytes});
    cl.draw(0, part.indexCount, 1);
}

gpu::View SeeThroughFx::depth_image(Gpu& gpu, const real_depth::Picture& picture, int view) {
    const int w = picture.width, h = picture.height;
    if (view < 0 || view > 1 || w <= 0 || h <= 0 || w > real_depth::kMaxSide || h > real_depth::kMaxSide) return {};
    const std::size_t side = std::size_t(w) * std::size_t(h);
    if (picture.meters.size() < 2 * side) return {};
    DepthImage& d = depthImages_[std::size_t(view)];
    gpu::Device& device = gpu.device();
    if (!d.image.id || d.width != w || d.height != h) {
        if (d.view.id) device.destroy_view(d.view);
        if (d.image.id) device.destroy_image(d.image);
        d = {};
        gpu::ImageDesc id{};
        id.usage.writeTransient = true;
        id.width = w;
        id.height = h;
        id.pixelFormat = gpu::PixelFormat::R32F;
        id.label = "see-through-depth";
        d.image = device.make_image(id);
        if (device.state(d.image) != gpu::ResourceState::Valid) return {};
        gpu::ViewDesc vd{};
        vd.texture.image = d.image;
        vd.label = "see-through-depth";
        d.view = device.make_view(vd);
        d.width = w;
        d.height = h;
    }
    // Once in every frame that draws it, before it is bound (a second draw before the commit shows what the first
    // wrote).
    if (d.writtenFrame != gpu.frame() + 1) {
        gpu.begin_transient_writes();
        gpu::ImageWrite write{};
        write.data = {picture.meters.data() + std::size_t(view) * side, side * sizeof(float)};
        write.dst.image = d.image;
        write.size.width = w;
        write.size.height = h;
        gpu.commands().write_image(write);
        d.writtenFrame = gpu.frame() + 1;
    }
    return d.view;
}

int SeeThroughFx::unpack(Gpu& gpu, const real_depth::Picture& picture) {
    const int w = picture.width, h = picture.height;
    if (!picture.image.sample || w <= 0 || h <= 0 || w > real_depth::kMaxSide || h > real_depth::kMaxSide) return 0;
    if (unpackedSerial_ == picture.serial && unpackedFrame_ == gpu.frame() + 1) return 0;
    gpu::Device& device = gpu.device();
    gpu::CommandList& cl = gpu.commands();
    int draws = 0;
    for (std::size_t view = 0; view < 2; ++view) {
        Target& t = unpacked_[view];
        if (!t.color.id || t.w != w || t.h != h) {
            destroy_target(device, t);
            TargetDesc desc;
            desc.label = "see-through-unpack";
            desc.width = w;
            desc.height = h;
            desc.colorFormat = gpu::PixelFormat::R32F;
            t = make_target(device, desc);
            if (!t.valid(device)) {
                destroy_target(device, t);
                return 0;
            }
        }
        const gpu::Pipeline p = pipeline(device, Prog::Unpack, t.format, 0);
        if (!p.id) return 0;
        cl.begin_pass(pass_into(t, "see-through-unpack"));
        cl.set_pipeline(p);
        gpu::Bindings b = fullscreen(gpu);
        b.views[VIEW_pt_tex_native] = gpu::View{picture.image.sample};
        b.samplers[SMP_pt_smp_native] = gpu.sampler(SamplerKind::Nearest);
        cl.set_bindings(b);
        pt_full_vs_params_t vu{};
        cl.set_uniforms(UB_pt_full_vs_params, gpu::Range{&vu, sizeof(vu)});
        pt_unpack_params_t fu{};
        fu.unpack[0] = picture.nearZ;
        fu.unpack[1] = picture.farZ;
        fu.unpack[2] = static_cast<float>(view);
        fu.unpack[3] = picture.image.bottomRow ? 1.0f : 0.0f;
        cl.set_uniforms(UB_pt_unpack_params, gpu::Range{&fu, sizeof(fu)});
        cl.draw(0, 3, 1);
        cl.end_pass();
        ++draws;
    }
    // Sampling moved a Vulkan image out of the layout it came in: a pass that only names it as its depth attachment
    // puts it back, as the runtime wants it before xrEndFrame.
    for (const std::uint32_t layer : picture.image.giveBack) {
        if (!layer) continue;
        gpu::PassDesc back;
        back.label = "see-through-depth-back";
        back.depth = gpu::View{layer};
        back.format.color = gpu::PixelFormat::None;
        back.format.depth = gpu::PixelFormat::Depth;
        back.format.samples = 1;
        back.depthLoad = gpu::LoadAction::Load;
        back.depthStore = gpu::StoreAction::Store;
        cl.begin_pass(back);
        cl.end_pass();
    }
    unpackedSerial_ = picture.serial;
    unpackedFrame_ = gpu.frame() + 1;
    return draws;
}

int SeeThroughFx::depth(Gpu& gpu, const TargetFormat& format, const SeeThroughDepth& d) {
    if (!d.picture || format.depth == gpu::PixelFormat::None) return 0;
    gpu::View image;
    if (d.picture->image.sample) {
        // Drawn by unpack() before the pass: nothing of another frame or picture is read.
        if (d.view >= 0 && d.view < 2 && unpackedSerial_ == d.picture->serial && unpackedFrame_ == gpu.frame() + 1)
            image = unpacked_[std::size_t(d.view)].texView;
    } else {
        image = depth_image(gpu, *d.picture, d.view);
    }
    if (!image.id) return 0;
    const gpu::Pipeline p = pipeline(gpu.device(), Prog::Depth, format, 0);
    if (!p.id) return 0;
    gpu::CommandList& cl = gpu.commands();
    cl.set_pipeline(p);
    gpu::Bindings b = fullscreen(gpu);
    b.views[VIEW_pt_tex_depth] = image;
    b.samplers[SMP_pt_smp_depth] = gpu.sampler(SamplerKind::Nearest);
    cl.set_bindings(b);
    pt_full_vs_params_t vu{};
    vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
    cl.set_uniforms(UB_pt_full_vs_params, gpu::Range{&vu, sizeof(vu)});
    pt_depth_params_t fu{};
    const Mat4 eyeFromDepth = d.depthFromEye.inverse();
    std::memcpy(fu.depth_from_eye, d.depthFromEye.m, sizeof(fu.depth_from_eye));
    std::memcpy(fu.eye_from_depth, eyeFromDepth.m, sizeof(fu.eye_from_depth));
    const auto four = [](float (&to)[4], const Vec4& v) {
        to[0] = v.x;
        to[1] = v.y;
        to[2] = v.z;
        to[3] = v.w;
    };
    four(fu.eye_rays, d.eyeRays);
    four(fu.depth_rays, d.depthRays);
    four(fu.proj, {d.projZ, d.projW, d.zeroToOne ? 1.0f : 0.0f, d.scale});
    // 3 cm and 1.5 %: what stands on a real floor or table is not eaten by the noise of its measure.
    for (int pick = 0; pick < 2; ++pick) {
        four(fu.margin, {0.03f * d.scale, 0.015f, float(pick), 0.0f});
        cl.set_uniforms(UB_pt_depth_params, gpu::Range{&fu, sizeof(fu)});
        cl.draw(0, 3, 1);
    }
    return 2;
}

Target* SeeThroughFx::coverage(gpu::Device& device, int eye, int width, int height) {
    Target& t = coverage_[std::size_t(eye)];
    if (t.color.id && t.w == width && t.h == height) return &t;
    destroy_target(device, t);
    TargetDesc d;
    d.label = eye == 0 ? "eye-cover-left" : "eye-cover-right";
    d.width = width;
    d.height = height;
    d.colorFormat = gpu::PixelFormat::Rgba8;
    d.depthFormat = gpu::PixelFormat::None;
    t = make_target(device, d);
    if (t.valid(device)) return &t;
    destroy_target(device, t);
    FA_ERROR("render", "Seeing through: cannot create a {}x{} image of an eye's coverage", width, height);
    return nullptr;
}

void SeeThroughFx::compose_pass(Gpu& gpu, Target& dst, gpu::View color, gpu::View cover, bool linear, bool decodeEye) {
    PassDesc pass = pass_into(dst, decodeEye ? "eye-submit" : "eye-compose");
    pass.colorLoad = gpu::LoadAction::Clear;
    pass.clearColor = {0.0f, 0.0f, 0.0f, 0.0f};
    pass.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pass);
    if (const gpu::Pipeline p = pipeline(gpu.device(), Prog::Compose, pass.format, 0); p.id) {
        cl.set_pipeline(p);
        gpu::Bindings b = fullscreen(gpu);
        b.views[VIEW_pt_tex_color] = color;
        b.views[VIEW_pt_tex_cover] = cover;
        b.samplers[SMP_pt_smp] = gpu.sampler(SamplerKind::Linear);
        cl.set_bindings(b);
        pt_full_vs_params_t vu{};
        vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
        cl.set_uniforms(UB_pt_full_vs_params, gpu::Range{&vu, sizeof(vu)});
        pt_compose_params_t fu{};
        fu.mode[0] = linear ? 1.0f : 0.0f;
        fu.mode[1] = decodeEye ? 1.0f : 0.0f;
        cl.set_uniforms(UB_pt_compose_params, gpu::Range{&fu, sizeof(fu)});
        cl.draw(0, 3, 1);
    }
    cl.end_pass();
}

void SeeThroughFx::compose(Gpu& gpu, Target& dst, gpu::View color, gpu::View cover, bool linear) {
    compose_pass(gpu, dst, color, cover, linear, false);
}

void SeeThroughFx::decode(Gpu& gpu, Target& dst, gpu::View eye) { compose_pass(gpu, dst, eye, eye, false, true); }

void SeeThroughFx::real(Gpu& gpu, Target& dst, gpu::View eye, gpu::View picture, const SeeThrough& see,
                        const Vec4& region) {
    PassDesc pass = pass_into(dst, "mirror");
    pass.colorLoad = gpu::LoadAction::Clear;
    pass.clearColor = {0.0f, 0.0f, 0.0f, 1.0f};
    pass.colorStore = gpu::StoreAction::Store;
    gpu::CommandList& cl = gpu.commands();
    cl.begin_pass(pass);
    if (const gpu::Pipeline p = pipeline(gpu.device(), Prog::Real, pass.format, 0); p.id) {
        cl.set_pipeline(p);
        gpu::Bindings b = fullscreen(gpu);
        b.views[VIEW_pt_tex_eye] = eye;
        b.views[VIEW_pt_tex_real] = picture;
        b.samplers[SMP_pt_smp] = gpu.sampler(SamplerKind::Linear);
        cl.set_bindings(b);
        pt_full_vs_params_t vu{};
        vu.flip[0] = gpu.is_gl() ? 1.0f : 0.0f;
        vu.region[0] = region.x;
        vu.region[1] = region.y;
        vu.region[2] = region.z;
        vu.region[3] = region.w;
        cl.set_uniforms(UB_pt_full_vs_params, gpu::Range{&vu, sizeof(vu)});
        pt_real_params_t fu{};
        fu.kind[0] = see.realWorld == RealWorld::Picture   ? 3.0f
                     : see.realWorld == RealWorld::Color   ? 2.0f
                     : see.realWorld == RealWorld::Pattern ? 1.0f
                                                           : 0.0f;
        fu.color[0] = see.color.x;
        fu.color[1] = see.color.y;
        fu.color[2] = see.color.z;
        fu.color[3] = 1.0f;
        cl.set_uniforms(UB_pt_real_params, gpu::Range{&fu, sizeof(fu)});
        cl.draw(0, 3, 1);
    }
    cl.end_pass();
}

void SeeThroughFx::free_targets(gpu::Device& device) {
    for (Target& t : coverage_) destroy_target(device, t);
    for (Target& t : unpacked_) destroy_target(device, t);
    unpackedSerial_ = unpackedFrame_ = 0;
    for (DepthImage& d : depthImages_) {
        if (d.view.id) device.destroy_view(d.view);
        if (d.image.id) device.destroy_image(d.image);
        d = {};
    }
}

// ---- the renderer's side ------------------------------------------------------------------------------------------

static_assert(sizeof(pt_fa_shadows_t) == sizeof(mesh_fa_shadows_t) && UB_pt_fa_shadows == UB_mesh_fa_shadows,
              "a RealSurface reads the shadow block of the meshes");

}  // namespace fa::render

namespace fa {

void Renderer::Impl::see_through_surfaces(World& world, const std::vector<MeshItem>& items,
                                          const SeeThroughShadows& shadows, const TargetFormat& format,
                                          const CameraInfo& cam) {
    for (const MeshItem& mi : items) {
        if (!mi.visible || !mi.mesh || mi.entity.is_null() || mi.terrain || mi.impostor || mi.anim) continue;
        const RealSurface* rs = world.get<RealSurface>(mi.entity);
        if (!rs) continue;
        SeeThroughSurface s;
        s.model = mi.model;
        s.viewProj = cam.drawViewProj;
        if (rs->show == RealSurfaceShow::Shadows) s.shadows = std::clamp(rs->shadowStrength, 0.0f, 1.0f);
        s.sun = shadows.sun;
        s.toSun = shadows.toSun;
        const bool mirrored = winds_backwards(mi, cam.view);
        for (const SubMesh& part : mi.mesh->parts) {
            seeThroughFx.surface(gpu, format, part, mirrored, s, shadows.block, shadows.bytes, shadows.atlas);
            ++stats.drawCalls;
        }
    }
}

namespace {

// The estimate is linear light; a scene that is not linear adds sRGB values up.
Vec3 in_scene_space(const Vec3& light, bool linear) {
    return linear ? light : Vec3{linear_to_srgb(light.x), linear_to_srgb(light.y), linear_to_srgb(light.z)};
}

}  // namespace

Color Renderer::Impl::room_ambient(const Color& scene, float weight, bool linear) const {
    const Vec3 room = in_scene_space(real_light::clamped(stereoView->seeThrough.light.ambient), linear);
    return {scene.r + (room.x - scene.r) * weight, scene.g + (room.y - scene.g) * weight,
            scene.b + (room.z - scene.b) * weight, scene.a};
}

void Renderer::Impl::room_sun(std::vector<LightData>& lights, Vec3& shadowDir, float weight, bool linear) const {
    const real_light::Estimate& light = stereoView->seeThrough.light;
    LightData* sun = nullptr;
    for (LightData& l : lights)
        if (l.pos.w == 0.0f && (!sun || l.rank < sun->rank || (l.rank == sun->rank && l.score > sun->score))) sun = &l;
    // A room with no direction brighter than the rest is all ambient: the sun goes out.
    const Vec3 toMain = light.hasMain ? normalize(light.toMain) : Vec3{0, 1, 0};
    const Vec3 color = light.hasMain ? in_scene_space(real_light::clamped(light.mainColor), linear) : Vec3{};
    if (!sun) {
        if (!light.hasMain) return;
        LightData own;
        own.pos = Vec4{toMain, 0.0f};
        own.color = Vec4{color * weight, 0.0f};
        own.dir = Vec4{-toMain, 1.0f};
        own.rank = 1;
        own.score = std::max({color.x, color.y, color.z}) * weight;
        lights.push_back(own);
        return;
    }
    const Vec3 was{sun->pos.x, sun->pos.y, sun->pos.z};
    Vec3 to = was;
    if (light.hasMain) {
        to = was + (toMain - was) * weight;
        to = dot(to, to) > 1e-6f ? normalize(to) : toMain;  // half way between two opposite ones
    }
    const Vec3 mixed = Vec3{sun->color.x, sun->color.y, sun->color.z} * (1.0f - weight) + color * weight;
    sun->pos = Vec4{to, 0.0f};
    sun->dir = Vec4{-to, sun->dir.w};
    sun->color = Vec4{mixed, sun->color.w};
    sun->score = std::max({mixed.x, mixed.y, mixed.z});
    if (sun->rank == 0) shadowDir = -to;
}

void Renderer::Impl::see_through_unpack() {
    const SeeThrough& see = stereoView->seeThrough;
    if (see.depth.picture) stats.drawCalls += seeThroughFx.unpack(gpu, *see.depth.picture);
}

void Renderer::Impl::see_through_depth(const TargetFormat& format, int eye, const CameraInfo& cam) {
    const SeeThrough& see = stereoView->seeThrough;
    if (!see.depth.picture || eye < 0 || eye > 1) return;
    const StereoEye& of = stereoView->eyes[std::size_t(eye)];
    const real_depth::View& measured = see.depth.views[std::size_t(eye)];
    SeeThroughDepth d;
    d.picture = see.depth.picture;
    d.view = eye;
    const Mat4 eyeToHead = Mat4::translate(of.offset) * Mat4::from_quat(of.turn);
    const Mat4 depthToHead = Mat4::translate(measured.pose.position) * Mat4::from_quat(measured.pose.orientation);
    d.depthFromEye = depthToHead.inverse() * eyeToHead;
    d.eyeRays = {std::tan(of.left), std::tan(of.right), std::tan(of.up), std::tan(of.down)};
    d.depthRays = {std::tan(measured.left), std::tan(measured.right), std::tan(measured.up), std::tan(measured.down)};
    d.projZ = cam.drawProj.at(2, 2);
    d.projW = cam.drawProj.at(3, 2);
    d.zeroToOne = gpu.depth_zero_to_one();
    d.scale = see.depthScale > 0.0f ? see.depthScale : 1.0f;
    stats.drawCalls += seeThroughFx.depth(gpu, format, d);
}

void Renderer::Impl::see_through_cover(int eye) {
    if (eye < 0 || eye > 1) return;
    if (Target* t = seeThroughFx.coverage(gpu.device(), eye, gameTarget.w, gameTarget.h))
        blit_into(*t, gameTarget.texView, false, Vec4{}, "eye-cover");
}

}  // namespace fa
