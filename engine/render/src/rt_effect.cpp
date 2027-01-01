#include "rt_effect.h"

#include <algorithm>
#include <cmath>

#include "fa/core/log.h"
#include "fa/render/rt_custom.h"
#include "rt_custom_passes.h"
#include "rt_gi.h"
#include "rt_scene.h"

namespace fa::render {

namespace {

// Named fields (the struct has grown eleven of them): a row lists what it turns on; usesTlas is true unless a row says otherwise.
const RtEffectKernelSpec kSpecs[] = {
    {.kernel = "rt_shadow"},
    // Moves the soft sun shadow's denoised visibility into the layout the lit pass reads (no ray query: no TLAS).
    {.kernel = "rt_shadow_pack", .usesTlas = false, .usesAux = true},
    {.kernel = "rt_ao"},
    {.kernel = "rt_reflect", .usesRecords = true, .usesGbuffer = true, .usesHit = true},
    // M79-P2a-3: the shadows of up to three point, spot and area lights (one visibility per channel), and the pack that puts them in the image the
    // lit pass reads next to the sun's.
    {.kernel = "rt_shadow_local", .usesLocal = true},
    {.kernel = "rt_shadow_local_pack", .usesTlas = false, .usesAux = true},
    {.kernel = "rt_refract", .usesRecords = true, .usesHit = true},
    // M125: what the glass casters let through toward the traced lights, beside a copy of the finished shadow image.
    {.kernel = "rt_shadow_tint", .usesRecords = true, .usesAux = true, .usesLocal = true, .outColumns = 2},
    // M79-P4a: the GI probes updated by rays (rt_gi.h): its own constants block, an RGBA16F band image, the atlas in the prepass slot.
    {.kernel = "rt_gi",
     .usesRecords = true,
     .usesHit = true,
     .paramsSize = std::uint32_t(sizeof(RtGiParams)),
     .outHalf = true},
    // M79-P4b-1: the per-pixel GI (rt_gi_pixel.hlsl): the prepass, the records, the hit constants, the probe atlas (the albedo's slot) and the grids' tail.
    {.kernel = "rt_gi_pixel",
     .usesRecords = true,
     .usesHit = true,
     .paramsSize = std::uint32_t(sizeof(RtGiPixelParams)),
     .usesAtlas = true},
    // M125: shadows from hundreds of lights (rayTracing.localShadows "many"): reservoirs drawn from the light grid and
    // reused from the last frame (gather, no rays), the neighbours' joined and one or two shadow rays (shade, diffuse and
    // specular light), and the image the lit pass reads (pack).
    {.kernel = "rt_many_gather",
     .usesGbuffer = true,
     .usesTlas = false,
     .usesAux = true,
     .outColumns = 2,
     .auxColumns = 2,
     .usesMany = true,
     .usesAux2 = true,
     .usesSceneLight = true},
    {.kernel = "rt_many_shade",
     .usesRecords = true,
     .usesGbuffer = true,
     .usesHit = true,
     .usesAux = true,
     .outHalf = true,  // its two images go to the denoiser: light, which half floats hold
     .auxColumns = 2,
     .usesMany = true,
     .usesOut2 = true,
     .usesSceneLight = true},
    {.kernel = "rt_many_pack", .usesTlas = false, .usesAux = true, .outColumns = 3, .usesAux2 = true, .srcWide = true},
    // The path tracer: it reads the prepass (what the raster hides), the records and the hit constants, its own image and the lights.
    {.kernel = "rt_pathtrace", .usesRecords = true, .usesHit = true, .readsOut = true, .usesLights = true},
};

void set4(float* dst, double x, double y, double z, double w) {
    dst[0] = float(x);
    dst[1] = float(y);
    dst[2] = float(z);
    dst[3] = float(w);
}

struct Pt {
    double x = 0, y = 0, z = 0;
};

Pt unproject(const Mat4& inv, double nx, double ny, double nz) {
    const double v[4] = {nx, ny, nz, 1.0};
    double r[4];
    for (int row = 0; row < 4; ++row) {
        double s = 0.0;
        for (int k = 0; k < 4; ++k) s += double(inv.at(k, row)) * v[k];
        r[row] = s;
    }
    const double w = std::fabs(r[3]) > 1e-30 ? r[3] : 1.0;
    return {r[0] / w, r[1] / w, r[2] / w};
}

// The origin and the direction of the pixel rays of `inv` (an inverse view-projection matrix) as affine functions of the pixel's ndc: both are
// affine because the depth of a point of a clip-space plane z = const is the same everywhere on it (a perspective's w and an orthographic
// camera's z depend on z only), so two planes give the direction scaled to a view depth of 1 and the origin at the view depth 0.
void ray_basis(const Mat4& inv, const Vec3& pos, const Vec3& fwd, bool zeroToOne, float* o0, float* ox, float* oy,
               float* d0, float* dx, float* dy) {
    const double zA = zeroToOne ? 0.5 : 0.0, zB = zeroToOne ? 0.9 : 0.8;
    const double corners[3][2] = {{0, 0}, {1, 0}, {0, 1}};
    Pt o[3], d[3];
    for (int i = 0; i < 3; ++i) {
        const Pt a = unproject(inv, corners[i][0], corners[i][1], zA);
        const Pt b = unproject(inv, corners[i][0], corners[i][1], zB);
        Pt dir{b.x - a.x, b.y - a.y, b.z - a.z};
        const double s = dir.x * fwd.x + dir.y * fwd.y + dir.z * fwd.z;
        if (std::fabs(s) < 1e-12) {  // a degenerate matrix: look along the camera's axis, so the pixel is on it
            dir = {fwd.x, fwd.y, fwd.z};
        } else {
            dir = {dir.x / s, dir.y / s, dir.z / s};
        }
        const double depth = (a.x - pos.x) * fwd.x + (a.y - pos.y) * fwd.y + (a.z - pos.z) * fwd.z;
        d[i] = dir;
        o[i] = {a.x - dir.x * depth, a.y - dir.y * depth, a.z - dir.z * depth};
    }
    set4(o0, o[0].x, o[0].y, o[0].z, 0);
    set4(ox, o[1].x - o[0].x, o[1].y - o[0].y, o[1].z - o[0].z, 0);
    set4(oy, o[2].x - o[0].x, o[2].y - o[0].y, o[2].z - o[0].z, 0);
    set4(d0, d[0].x, d[0].y, d[0].z, 0);
    set4(dx, d[1].x - d[0].x, d[1].y - d[0].y, d[1].z - d[0].z, 0);
    set4(dy, d[2].x - d[0].x, d[2].y - d[0].y, d[2].z - d[0].z, 0);
}

}  // namespace

const RtEffectKernelSpec* find_rt_effect_spec(std::string_view kernel) {
    for (const RtEffectKernelSpec& s : kSpecs)
        if (s.kernel == kernel) return &s;
    return nullptr;
}

gpu::ShaderDesc rt_effect_shader_desc(const rt_kernels::RtKernel& kernel, const RtEffectKernelSpec& spec,
                                      gpu::Backend backend) {
    using namespace gpu;
    ShaderDesc d;
    d.label = kernel.name.data();  // the table's names are string literals
    switch (backend) {
        case Backend::D3d12:
            if (kernel.dxil.empty()) return d;
            d.computeFunc.bytecode = Range{kernel.dxil.data(), kernel.dxil.size()};
            break;
        case Backend::Vulkan:
            if (kernel.spirv.empty()) return d;
            d.computeFunc.bytecode = Range{kernel.spirv.data(), kernel.spirv.size()};
            break;
        case Backend::Metal:
        case Backend::Recording:
            if (kernel.msl.empty()) return d;
            d.computeFunc.source = kernel.msl.data();
            d.computeFunc.entry = kernel.name.data();
            d.mtlThreadsPerThreadgroup[0] = 8;
            d.mtlThreadsPerThreadgroup[1] = 8;
            d.mtlThreadsPerThreadgroup[2] = 1;
            break;
        default: return d;  // no ray queries on the other backends
    }
    if (spec.usesTlas) {
        d.usesRayQuery = true;
        // The TLAS: t0 / binding 0 / buffer(0).
        d.accelStructures[0].stage = ShaderStage::Compute;
        d.accelStructures[0].binding.hlslRegister = 0;
        d.accelStructures[0].binding.mslIndex = 0;
        d.accelStructures[0].binding.spirvSet = 0;
        d.accelStructures[0].binding.spirvBinding = 0;
    }
    // The constants: b0 / binding 2 / buffer(1).
    d.uniformBlocks[RtEffectBindings::kUniformParams].stage = ShaderStage::Compute;
    d.uniformBlocks[RtEffectBindings::kUniformParams].size =
        spec.paramsSize ? spec.paramsSize : std::uint32_t(sizeof(RtEffectParams));
    d.uniformBlocks[RtEffectBindings::kUniformParams].binding.hlslRegister = 0;
    d.uniformBlocks[RtEffectBindings::kUniformParams].binding.mslIndex = 1;
    d.uniformBlocks[RtEffectBindings::kUniformParams].binding.spirvSet = 0;
    d.uniformBlocks[RtEffectBindings::kUniformParams].binding.spirvBinding = 2;
    // The output: u0 / binding 1 / texture(0).
    ShaderStorageImageView& out = d.views[RtEffectBindings::kViewOut].storageImage;
    out.stage = ShaderStage::Compute;
    out.imageType = ImageType::Tex2d;
    out.accessFormat = spec.outHalf ? PixelFormat::Rgba16F : PixelFormat::Rgba32F;
    out.writeonly = !spec.readsOut;
    out.binding.hlslRegister = 0;
    out.binding.mslIndex = 0;
    out.binding.spirvSet = 0;
    out.binding.spirvBinding = 1;
    auto texture = [&](int slot, int reg, int msl, int vk) {
        ShaderTextureView& t = d.views[slot].texture;
        t.stage = ShaderStage::Compute;
        t.imageType = ImageType::Tex2d;
        t.sampleType = ImageSampleType::UnfilterableFloat;
        t.binding.hlslRegister = std::uint8_t(reg);
        t.binding.mslIndex = std::uint8_t(msl);
        t.binding.spirvSet = 0;
        t.binding.spirvBinding = std::uint8_t(vk);
    };
    texture(RtEffectBindings::kViewPrepass, 1, 1, 3);  // t1 / binding 3 / texture(1)
    if (spec.usesRecords) {  // t2 / binding 4 / buffer(8): Sokol's Metal numbers the storage buffers 8 .. 23 (the uniform blocks 0 .. 7)
        ShaderStorageBufferView& r = d.views[RtEffectBindings::kViewRecords].storageBuffer;
        r.stage = ShaderStage::Compute;
        r.readonly = true;
        r.binding.hlslRegister = 2;
        r.binding.mslIndex = 8;
        r.binding.spirvSet = 0;
        r.binding.spirvBinding = 4;
    }
    if (spec.usesGbuffer) {
        texture(RtEffectBindings::kViewAlbedo, 3, 2, 5);    // t3 / binding 5 / texture(2)
        texture(RtEffectBindings::kViewMaterial, 4, 3, 6);  // t4 / binding 6 / texture(3)
    }
    if (spec.usesAtlas)
        texture(RtEffectBindings::kViewAlbedo, 3, 2, 5);                 // t3 / binding 5 / texture(2): the probe atlas
    if (spec.usesAux) texture(RtEffectBindings::kViewAux, 5, 4, 9);      // t5 / binding 9 / texture(4)
    if (spec.usesAux2) texture(RtEffectBindings::kViewAux2, 15, 7, 25);  // t15 / binding 25 / texture(7)
    if (spec.usesOut2) {                                                 // u2 / binding 26 / texture(8)
        ShaderStorageImageView& second = d.views[RtEffectBindings::kViewOut2].storageImage;
        second = out;
        second.binding.hlslRegister = 2;
        second.binding.mslIndex = 8;
        second.binding.spirvBinding = 26;
    }
    if (spec.usesMany) {  // b2 / binding 8 / buffer(4)
        ShaderUniformBlock& m = d.uniformBlocks[RtEffectBindings::kUniformLights];
        m.stage = ShaderStage::Compute;
        m.size = std::uint32_t(sizeof(RtManyParams));
        m.binding.hlslRegister = 2;
        m.binding.mslIndex = 4;
        m.binding.spirvSet = 0;
        m.binding.spirvBinding = 8;
    }
    if (spec.usesHit || spec.usesLocal) {  // b1 / binding 7 / buffer(3)
        ShaderUniformBlock& h = d.uniformBlocks[RtEffectBindings::kUniformHit];
        h.stage = ShaderStage::Compute;
        h.size = std::uint32_t(spec.usesLocal ? sizeof(RtLocalParams) : sizeof(RtHitParams));
        h.binding.hlslRegister = 1;
        h.binding.mslIndex = 3;
        h.binding.spirvSet = 0;
        h.binding.spirvBinding = 7;
    }
    if (spec.usesCustom) {
        ShaderUniformBlock& c = d.uniformBlocks[RtEffectBindings::kUniformLights];  // b2 / binding 8 / buffer(4)
        c.stage = ShaderStage::Compute;
        c.size = std::uint32_t(sizeof(RtCustomBand));
        c.binding.hlslRegister = 2;
        c.binding.mslIndex = 4;
        c.binding.spirvSet = 0;
        c.binding.spirvBinding = 8;
        ShaderStorageBufferView& h = d.views[RtEffectBindings::kViewCustomHits].storageBuffer;
        h.stage = ShaderStage::Compute;
        h.readonly = false;
        h.hlslRegisterU = 1;
        h.binding.mslIndex = 15;
        h.binding.spirvSet = 0;
        h.binding.spirvBinding = 23;
        ShaderStorageBufferView& r = d.views[RtEffectBindings::kViewCustomRows].storageBuffer;
        r.stage = ShaderStage::Compute;
        r.readonly = true;
        r.binding.hlslRegister = 14;
        r.binding.mslIndex = 16;
        r.binding.spirvSet = 0;
        r.binding.spirvBinding = 24;
    }
    if (spec.usesLights) {  // b2 / binding 8 / buffer(4)
        ShaderUniformBlock& l = d.uniformBlocks[RtEffectBindings::kUniformLights];
        l.stage = ShaderStage::Compute;
        l.size = std::uint32_t(sizeof(RtLightParams));
        l.binding.hlslRegister = 2;
        l.binding.mslIndex = 4;
        l.binding.spirvSet = 0;
        l.binding.spirvBinding = 8;
    }
    if (spec.usesSurfaces)
        RtSurfaces::declare(d, backend, RtEffectBindings::kViewGeometry, RtEffectBindings::kViewSurfaces);
    if (spec.usesSceneLight) RtSceneLight::declare(d, backend);
    if (rt_effect_needs_sampler(backend)) {
        // Sokol (Metal) wants every texture view paired with a sampler slot even when the kernel reads the texel with `read`: the nearest one.
        d.samplers[RtEffectBindings::kSampler].stage = ShaderStage::Compute;
        d.samplers[RtEffectBindings::kSampler].samplerType = SamplerType::Nonfiltering;
        d.samplers[RtEffectBindings::kSampler].binding.mslIndex = 0;
        int pairs = 0;
        for (int slot = 0; slot < kMaxViews; ++slot) {
            if (d.views[slot].texture.stage != ShaderStage::Compute) continue;
            d.textureSamplerPairs[pairs].stage = ShaderStage::Compute;
            d.textureSamplerPairs[pairs].viewSlot = std::uint8_t(slot);
            d.textureSamplerPairs[pairs].samplerSlot = std::uint8_t(RtEffectBindings::kSampler);
            ++pairs;
        }
    }
    return d;
}

static bool kernel_has_code(gpu::Backend backend, const rt_kernels::RtKernel& k) {
    return backend == gpu::Backend::D3d12    ? !k.dxil.empty()
           : backend == gpu::Backend::Vulkan ? !k.spirv.empty()
                                             : !k.msl.empty();
}

bool rt_effect_kernel_ready(gpu::Backend backend, std::string_view kernel) {
    const rt_kernels::RtKernel* k = rt_kernels::find_rt_kernel(kernel);
    return k && kernel_has_code(backend, *k);
}

bool rt_surface_kernels_ready(gpu::Backend backend, std::string* why) {
    for (const rt_kernels::RtKernel& k : rt_kernels::all_rt_kernels()) {
        if (!k.name.ends_with("_full")) continue;
        if (!kernel_has_code(backend, k)) {
            if (why) *why = "the kernel " + std::string(k.name) + " has no code for this graphics backend";
            return false;
        }
    }
    return true;
}

bool rt_effect_needs_sampler(gpu::Backend backend) {
    return backend == gpu::Backend::Metal || backend == gpu::Backend::Recording;
}

void fill_rt_effect_camera(RtEffectParams& p, const CameraGeometry& cam, int w, int h, bool zeroToOne) {
    const double fw = double(std::max(w, 1)), fh = double(std::max(h, 1));
    set4(p.camera, cam.position.x, cam.position.y, cam.position.z, cam.perspective ? 0.0 : 1.0);
    set4(p.image, fw, fh, 1.0 / fw, 1.0 / fh);
    ray_basis(cam.drawInvViewProj, cam.position, cam.forward, zeroToOne, p.rayO0, p.rayOX, p.rayOY, p.rayD0, p.rayDX,
              p.rayDY);
    ray_basis(cam.invViewProj, cam.position, cam.forward, zeroToOne, p.uRayO0, p.uRayOX, p.uRayOY, p.uRayD0, p.uRayDX,
              p.uRayDY);
    set4(p.viewRight, cam.right.x, cam.right.y, cam.right.z, 0);
    set4(p.viewUp, cam.up.x, cam.up.y, cam.up.z, 0);
    set4(p.viewBack, -cam.forward.x, -cam.forward.y, -cam.forward.z, 0);
    float* rows[4] = {p.viewProj0, p.viewProj1, p.viewProj2, p.viewProj3};
    for (int r = 0; r < 4; ++r)
        for (int c = 0; c < 4; ++c) rows[r][c] = cam.viewProj.at(c, r);
}

std::uint32_t rt_effect_seed(std::uint64_t frameSerial) {
    std::uint64_t z = frameSerial + 0x9E3779B97F4A7C15ull;  // splitmix64
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    z ^= z >> 31;
    return std::uint32_t(z >> 32);
}

RtEffects::Kernel* RtEffects::kernel_for(Gpu& gpu, const rt_kernels::RtKernel& k, const RtEffectKernelSpec& spec,
                                         std::string* why) {
    Kernel& kn = kernels_[std::string(k.name)];
    if (kn.state == 0) {
        gpu::Device& device = gpu.device();
        const gpu::ShaderDesc desc = rt_effect_shader_desc(k, spec, device.backend());
        if (!desc.compute()) {
            kn.state = -1;
            kn.why = std::string("the kernel ") + std::string(k.name) + " has no code for this graphics backend";
        } else {
            kn.shader = device.make_shader(desc);
            if (!kn.shader.id || device.state(kn.shader) != gpu::ResourceState::Valid) {
                if (kn.shader.id) gpu.destroy_shader(kn.shader);
                kn.shader = {};
                kn.state = -1;
                kn.why = std::string("this device refused the kernel ") + std::string(k.name);
            } else {
                kn.state = 1;
            }
        }
    }
    if (kn.state < 0) {
        if (why) *why = kn.why;
        return nullptr;
    }
    return &kn;
}

gpu::View RtEffects::records_view(Gpu& gpu, gpu::Buffer records) {
    gpu::Device& device = gpu.device();
    if (!records.id) return {};
    if (recordsView_.id && recordsBuffer_.id == records.id) return recordsView_;
    if (recordsView_.id) device.destroy_view(recordsView_);
    recordsView_ = {};
    recordsBuffer_ = {};
    gpu::ViewDesc vd{};
    vd.storageBuffer.buffer = records;
    vd.storageBuffer.structureStride =
        int(sizeof(RtInstanceRecord));  // the kernels declare StructuredBuffer<RtInstanceRecord>
    vd.label = "rt effect records";
    const gpu::View v = device.make_view(vd);
    if (!v.id || device.state(v) != gpu::ResourceState::Valid) {
        if (v.id) device.destroy_view(v);
        return {};
    }
    recordsView_ = v;
    recordsBuffer_ = records;
    return v;
}

const RtEffectImage* RtEffects::find_image(const std::string& job, const std::string& effect) const {
    const auto it = images_.find(job + "/" + effect);
    return it != images_.end() && it->second && it->second->image.id ? it->second.get() : nullptr;
}

RtEffectImage* RtEffects::image_for(Gpu& gpu, const std::string& key, const std::string& effect, const std::string& job,
                                    int w, int h, bool reads, gpu::PixelFormat format, std::string* why) {
    gpu::Device& device = gpu.device();
    std::unique_ptr<RtEffectImage>& slot = images_[key];
    if (!slot) slot = std::make_unique<RtEffectImage>();
    RtEffectImage& img = *slot;
    if (img.image.id && (img.width != w || img.height != h)) {
        device.destroy_view(img.storage);
        device.destroy_view(img.texture);
        device.destroy_image(img.image);
        img = RtEffectImage{};
    }
    if (!img.image.id) {
        const gpu::PixelFormatCaps caps = device.pixel_format_caps(format);
        if (!caps.write || !caps.sample) {
            *why = "this device cannot write a float RGBA image from a compute shader and sample it";
            images_.erase(key);
            return nullptr;
        }
        if (reads && !caps.read) {
            *why = "this device cannot read a 32-bit float RGBA image from a compute shader (the path tracer "
                   "accumulates in one)";
            images_.erase(key);
            return nullptr;
        }
        gpu::ImageDesc id{};
        id.type = gpu::ImageType::Tex2d;
        id.width = w;
        id.height = h;
        id.numMipmaps = 1;
        id.sampleCount = 1;
        id.pixelFormat = format;
        id.usage.storageImage = true;
        const std::string label = "rt " + effect + " " + job;
        id.label = label.c_str();
        img.image = device.make_image(id);
        gpu::ViewDesc vd{};
        vd.storageImage.image = img.image;
        vd.label = "rt effect storage view";
        img.storage = img.image.id ? device.make_view(vd) : gpu::View{};
        vd = gpu::ViewDesc{};
        vd.texture.image = img.image;
        vd.label = "rt effect texture view";
        img.texture = img.image.id ? device.make_view(vd) : gpu::View{};
        const bool ok = img.image.id && device.state(img.image) == gpu::ResourceState::Valid && img.storage.id &&
                        device.state(img.storage) == gpu::ResourceState::Valid && img.texture.id &&
                        device.state(img.texture) == gpu::ResourceState::Valid;
        if (!ok) {
            if (img.storage.id) device.destroy_view(img.storage);
            if (img.texture.id) device.destroy_view(img.texture);
            if (img.image.id) device.destroy_image(img.image);
            images_.erase(key);
            *why = "this device could not make the " + std::to_string(w) + " x " + std::to_string(h) +
                   " image of the effect";
            return nullptr;
        }
        img.width = w;
        img.height = h;
        img.serial = ++imageSerial_;
    }
    return &img;
}

RtEffectOutput RtEffects::add_pass(FrameGraph& graph, Gpu& gpu, const RtEffectRequest& req) {
    RtEffectOutput result;
    const rt_kernels::RtKernel* kernel = rt_kernels::find_rt_kernel(req.kernel);
    const RtEffectKernelSpec* spec = find_rt_effect_spec(req.kernel);
    if (!kernel || !spec) {
        result.why = rt_kernels::kAvailable
                         ? "the ray traced kernel \"" + req.kernel + "\" is not in the kernel table"
                         : "ray tracing is not available on this platform (the web player has no ray tracing kernels)";
        return result;
    }
    const bool fromImage = req.srcImage != nullptr;
    const bool auxFromImage = req.auxImage != nullptr;
    if (!req.camera || !req.scene || !(fromImage ? req.srcRes.valid() : req.prepass.valid()) || req.width < 1 ||
        req.height < 1 || (spec->usesHit && !spec->usesRecords) || (spec->usesLocal && spec->usesHit) ||
        (spec->usesGbuffer && !(req.gbufferAlbedo.valid() && req.gbufferMaterial.valid())) ||
        (spec->usesAtlas && (spec->usesGbuffer || !req.atlas)) ||
        (spec->usesAux && !(auxFromImage ? req.auxRes.valid() || req.auxImage->image.id : req.aux.valid())) ||
        (spec->usesAux2 && !(req.aux2Image ? req.aux2Res.valid() || req.aux2Image->image.id : req.aux2.valid())) ||
        (spec->readsOut && !req.prepass.valid())) {
        result.why = "the request of " + req.effect + " lacks its camera, its scene, its prepass or its size";
        return result;
    }
    if (!gpu.has_device()) {
        result.why = "there is no graphics device";
        return result;
    }
    // With the scene's surfaces on, a kernel that has a `_full` twin runs as it: the same kernel, which reads the surfaces
    // and textures at its hits. A twin this backend cannot run leaves the flat one.
    Kernel* kn = nullptr;
    RtEffectKernelSpec fullSpec;
    if (req.scene->surfaces().readable()) {
        if (const rt_kernels::RtKernel* twin = rt_kernels::find_rt_kernel(req.kernel + "_full")) {
            fullSpec = *spec;
            fullSpec.usesRecords = true;
            fullSpec.usesSurfaces = true;
            fullSpec.usesSceneLight = spec->usesSceneLight || spec->usesHit;
            std::string refused;
            kn = kernel_for(gpu, *twin, fullSpec, &refused);
            if (kn)
                spec = &fullSpec;
            else if (warned_.insert(std::string(twin->name)).second)
                FA_WARN("render", "Ray tracing: {}; its hits have the flat colour of their materials.", refused);
        }
    }
    if (!kn) kn = kernel_for(gpu, *kernel, *spec, &result.why);
    if (!kn) return result;
    kn->lastUsed = req.frameSerial;
    // With custom materials to run, the `_custom` twin of that `_full` kernel: kn stays for a frame that cannot.
    Kernel* custom = nullptr;
    RtEffectKernelSpec customSpec;
    if (spec->usesSurfaces && spec->usesHit && req.custom && req.scene->custom_passes() > 0) {
        if (const rt_kernels::RtKernel* twin = rt_kernels::find_rt_kernel(req.kernel + "_custom")) {
            customSpec = *spec;
            customSpec.usesCustom = true;
            std::string refused;
            custom = kernel_for(gpu, *twin, customSpec, &refused);
            if (custom)
                custom->lastUsed = req.frameSerial;
            else if (warned_.insert(std::string(twin->name)).second)
                FA_WARN("render", "Ray tracing: {}; custom materials show their constants at ray hits.", refused);
        }
    }

    // The output image: one per effect and camera, made again when the camera's rectangle changes size.
    const std::string key = req.job + "/" + req.effect;
    const int outWidth = req.width * spec->outColumns;
    const gpu::PixelFormat format = spec->outHalf ? gpu::PixelFormat::Rgba16F : gpu::PixelFormat::Rgba32F;
    RtEffectImage* made =
        image_for(gpu, key, req.effect, req.job, outWidth, req.height, spec->readsOut, format, &result.why);
    if (!made) return result;
    RtEffectImage& img = *made;
    RtEffectImage* second = nullptr;
    if (spec->usesOut2) {
        second =
            image_for(gpu, key + "#2", req.effect + "#2", req.job, outWidth, req.height, false, format, &result.why);
        if (!second) return result;
        second->ran = false;
        second->lastUsed = req.frameSerial;
    }
    img.ran = false;
    img.lastUsed = req.frameSerial;

    RtEffectParams params{};
    fill_rt_effect_camera(params, *req.camera, req.width, req.height, req.zeroToOne);
    set4(params.lightDir, req.lightDir[0], req.lightDir[1], req.lightDir[2], 0.0);
    params.frame[0] = std::uint32_t(req.frameSerial);
    params.frame[1] = rt_effect_seed(req.frameSerial);
    params.frame[2] = std::uint32_t(std::clamp(req.raysPerPixel, 1, 64));
    params.frame[3] = 0;
    for (int i = 0; i < 4; ++i) {
        params.user0[i] = req.user0[i];
        params.user1[i] = req.user1[i];
    }

    TransientDesc imp;
    imp.width = outWidth;
    imp.height = req.height;
    imp.format = TargetFormat{format, gpu::PixelFormat::None, 1};
    imp.label = req.job + "/rt-" + req.effect + "-image";
    result.res = graph.import_target(imp.label, std::uint64_t(img.image.id), imp);

    GraphPass pass;
    pass.name = req.job + "/rt-" + req.effect;
    pass.reads.push_back(fromImage ? req.srcRes : req.prepass.res);
    // An image of an earlier frame has no resource in this graph yet: it is imported here.
    const auto imported = [&](const RtEffectImage& image, const char* what) {
        TransientDesc old = imp;
        old.width = image.width;
        old.height = image.height;
        old.label = req.job + "/rt-" + req.effect + what;
        return graph.import_target(old.label, std::uint64_t(image.image.id), old);
    };
    if (spec->usesAux)
        pass.reads.push_back(!auxFromImage        ? req.aux.res
                             : req.auxRes.valid() ? req.auxRes
                                                  : imported(*req.auxImage, "-history"));
    if (spec->usesAux2)
        pass.reads.push_back(!req.aux2Image        ? req.aux2.res
                             : req.aux2Res.valid() ? req.aux2Res
                                                   : imported(*req.aux2Image, "-history2"));
    if (spec->usesGbuffer) {
        pass.reads.push_back(req.gbufferAlbedo.res);
        pass.reads.push_back(req.gbufferMaterial.res);
    }
    pass.writes.push_back(result.res);
    if (second) {
        TransientDesc other = imp;
        other.label = req.job + "/rt-" + req.effect + "-image2";
        result.res2 = graph.import_target(other.label, std::uint64_t(second->image.id), other);
        pass.writes.push_back(result.res2);
    }
    if (!req.after.empty()) pass.after.push_back(req.after);
    const bool usesRecords = spec->usesRecords, usesGbuffer = spec->usesGbuffer, usesHit = spec->usesHit,
               usesTlas = spec->usesTlas, usesAux = spec->usesAux, usesLocal = spec->usesLocal;
    const RtHitParams hit = req.hit;
    const RtLightParams lights = req.lights;
    const bool usesLights = spec->usesLights, usesAtlas = spec->usesAtlas, usesSurfaces = spec->usesSurfaces;
    const bool usesSceneLight = spec->usesSceneLight, usesMany = spec->usesMany, usesAux2 = spec->usesAux2,
               srcWide = spec->srcWide;
    const int outColumns = spec->outColumns, auxColumns = spec->auxColumns;
    const RtManyParams many = req.many;
    const RtEffectImage* aux2Image = req.aux2Image;
    const PrepassRef aux2 = req.aux2;
    const std::function<void(RtSceneLightFrame&)> sceneLight = req.sceneLight;
    const RtGiPixelTail giTail = req.giTail;
    const std::function<gpu::View()> atlasView = req.atlas;
    const std::function<RtPrepare(RtEffectParams&, const RtEffectImage&)> prepare = req.prepare;
    const RtLocalParams local = req.local;
    const RtEffectImage* srcImage = req.srcImage;
    const RtEffectImage* auxImage = req.auxImage;
    const bool auxOwnSize = req.auxOwnSize;
    const PrepassRef aux = req.aux;
    const bool needsSampler = rt_effect_needs_sampler(gpu.device().backend());
    const PrepassRef prepass = req.prepass, albedo = req.gbufferAlbedo, material = req.gbufferMaterial;
    RtScene* scene = req.scene;
    int* drawCalls = req.drawCalls;
    const gpu::Shader shader = kn->shader;
    const gpu::Shader customShader = custom ? custom->shader : gpu::Shader{};
    RtCustomMaterials* materials = req.custom;
    const Vec3 cameraPos = req.camera->position;  // the view's own: a second view has another
    RtEffectImage* out = &img;
    Gpu* gpuPtr = &gpu;
    pass.execute = [this, gpuPtr, scene, drawCalls, shader, out, prepass, albedo, material, aux, srcImage, auxImage,
                    usesRecords, usesGbuffer, usesHit, usesTlas, usesAux, usesLocal, usesLights, usesAtlas,
                    usesSurfaces, usesSceneLight, sceneLight, needsSampler, params, hit, local, lights, giTail,
                    atlasView, prepare, key, customShader, materials, cameraPos, name = pass.name, outColumns,
                    auxColumns, auxOwnSize, srcWide, usesMany, many, usesAux2, aux2Image, aux2,
                    second](const PassContext& c) {
        out->ran = false;
        if (second) second->ran = false;
        gpu::CommandList* list = c.commands();
        if (!list) return;
        gpu::AccelStructure tlas{};
        if (usesTlas) {
            tlas = scene->tlas();  // none while the scene has no instance: the lit pass keeps its own shadows
            if (!tlas.valid()) return;
        }
        // The screen's width: the inputs have it, and the kernel runs over it.
        const int screenW = out->width / outColumns;
        gpu::View inView{};
        if (srcImage) {
            // The image of another effect: nothing to do when that one did not run this frame (it says why itself).
            const bool fits = srcImage->width == screenW || (srcWide && srcImage->width == screenW * 2);
            if (!srcImage->ran || !fits || srcImage->height != out->height) return;
            inView = srcImage->texture;
        } else {
            const Target* pre = prepass.target(c);
            if (!pre || !pre->texView.id) return;
            if (pre->w != screenW || pre->h != out->height) {
                // The prepass has another size than the image this pass was declared for (a resize between the plan and the frame): the
                // next frame makes the image again; say so once so a mismatch that lasts is not silent.
                // Said once per effect, not once per pair of sizes: under dynamic resolution the sizes change often.
                note_failure(key,
                             "the prepass is " + std::to_string(pre->w) + " x " + std::to_string(pre->h) +
                                 " but the effect's image is " + std::to_string(out->width) + " x " +
                                 std::to_string(out->height),
                             "the prepass and the effect's image have different sizes");
                return;
            }
            inView = pre->texView;
        }
        gpu::View auxView{};
        if (usesAux && auxImage) {
            // The image of another effect (the local shadows' trace, when it is not denoised): nothing to do when it did not run this frame.
            if (!auxImage->ran) return;
            if (!auxOwnSize && (auxImage->width != screenW * auxColumns || auxImage->height != out->height)) return;
            auxView = auxImage->texture;
        } else if (usesAux) {
            const Target* a = aux.target(c);
            if (!a || !a->texView.id) return;
            auxView = a->texView;
        }
        gpu::View aux2View{};
        if (usesAux2 && aux2Image) {
            if (!aux2Image->ran || aux2Image->width != screenW || aux2Image->height != out->height) return;
            aux2View = aux2Image->texture;
        } else if (usesAux2) {
            const Target* a = aux2.target(c);
            if (!a || !a->texView.id || a->w != screenW || a->h != out->height) return;
            aux2View = a->texView;
        }
        gpu::Bindings b{};
        b.views[RtEffectBindings::kViewOut] = out->storage;
        if (usesAux2) b.views[RtEffectBindings::kViewAux2] = aux2View;
        if (second) b.views[RtEffectBindings::kViewOut2] = second->storage;
        b.views[RtEffectBindings::kViewPrepass] = inView;
        if (usesAux) b.views[RtEffectBindings::kViewAux] = auxView;
        if (usesTlas) b.accelStructures[0] = tlas;
        if (needsSampler) b.samplers[RtEffectBindings::kSampler] = gpuPtr->sampler(SamplerKind::Nearest);
        if (usesRecords) {
            const gpu::View rv = records_view(*gpuPtr, scene->records_buffer());
            if (!rv.id) return;
            b.views[RtEffectBindings::kViewRecords] = rv;
        }
        if (usesGbuffer) {
            const Target* a = albedo.target(c);
            const Target* m = material.target(c);
            if (!a || !m || !a->texView.id || !m->texView.id) return;
            b.views[RtEffectBindings::kViewAlbedo] = a->texView;
            b.views[RtEffectBindings::kViewMaterial] = m->texView;
        }
        if (usesAtlas) {
            const gpu::View av =
                atlasView();  // the renderer's probe atlas as it is now (it may have been made again since the plan)
            if (!av.id) return;
            b.views[RtEffectBindings::kViewAlbedo] = av;
        }
        if (usesSurfaces &&
            !scene->surfaces().bind(b, RtEffectBindings::kViewGeometry, RtEffectBindings::kViewSurfaces)) {
            note_failure(key, "the buffers of what a ray hit reads could not be made (out of graphics memory)");
            return;
        }
        RtSceneLightFrame lit{};
        if (usesSceneLight) {
            if (sceneLight) sceneLight(lit);
            if (!sceneLight_.bind(gpuPtr->device(), b, lit)) {
                note_failure(key, "the buffers of what lights a ray hit could not be made (out of graphics memory)");
                return;
            }
        }
        // The hit buffer and the rows of the custom materials; without them this frame runs the kernel that keeps their
        // constants.
        const std::uint32_t width = std::uint32_t(out->width), height = std::uint32_t(out->height);
        const std::uint32_t bandRows = rt_custom_band_rows(width, height);
        gpu::View customRows{}, customHits{};
        if (customShader.id && gpuPtr->device().features().dispatchIndirect) {
            customRows = scene->custom_rows_view();
            if (customRows.id)
                customHits = materials->hits(*gpuPtr, rt_custom_hit_bytes(std::uint64_t(width) * bandRows));
        }
        const bool runsCustom = customHits.id != 0;
        const gpu::Pipeline pip = gpuPtr->compute_pipeline(runsCustom ? customShader : shader);
        if (gpuPtr->device().state(pip) != gpu::ResourceState::Valid) {
            note_failure(key, "the graphics driver refused the compute pipeline of the kernel " + name);
            return;
        }
        clear_failure(key);
        RtEffectParams frameParams = params;
        if (prepare) {
            const RtPrepare what = prepare(frameParams, *out);
            if (what == RtPrepare::Skip) return;
            if (what == RtPrepare::Hold) {
                out->ran = true;
                if (second) second->ran = true;
                return;
            }
        }
        // One dispatch of the kernel over `rows` rows of the image; in the custom materials' phases 2 (one group) and 1
        // (indirect, over the list) `band` says which.
        const auto run_kernel = [&](const RtCustomBand* band, int rows) {
            list->begin_compute_pass(name.c_str());
            list->set_pipeline(pip);
            if (usesSurfaces) list->use_texture_table(scene->surfaces().texture_views());
            list->set_bindings(b);
            if (usesAtlas) {
                const RtGiPixelParams full{frameParams, giTail};
                list->set_uniforms(RtEffectBindings::kUniformParams, gpu::Range{&full, sizeof full});
            } else {
                list->set_uniforms(RtEffectBindings::kUniformParams, gpu::Range{&frameParams, sizeof frameParams});
            }
            if (usesHit) list->set_uniforms(RtEffectBindings::kUniformHit, gpu::Range{&hit, sizeof hit});
            if (usesLights) list->set_uniforms(RtEffectBindings::kUniformLights, gpu::Range{&lights, sizeof lights});
            if (usesMany) list->set_uniforms(RtEffectBindings::kUniformLights, gpu::Range{&many, sizeof many});
            if (usesLocal) list->set_uniforms(RtEffectBindings::kUniformHit, gpu::Range{&local, sizeof local});
            if (usesSceneLight)
                list->set_uniforms(RtEffectBindings::kUniformSceneLight, gpu::Range{&lit.params, sizeof lit.params});
            if (band) list->set_uniforms(RtEffectBindings::kUniformLights, gpu::Range{band, sizeof *band});
            if (band && band->phase == 1)
                list->dispatch_indirect(materials->hit_buffer(), std::size_t(rt_custom_args_offset(band->capacity, 0)));
            else if (band && band->phase == 2)
                list->dispatch(1, 1, 1);
            else
                list->dispatch((screenW + 7) / 8, (rows + 7) / 8, 1);
            list->end_pass();
            if (drawCalls) ++*drawCalls;
        };
        if (!runsCustom) {
            run_kernel(nullptr, out->height);
        } else {
            // Band by band (rt_custom.hlsli, "The phases"): empty the list, trace and record, the material passes, light
            // the records. Where no ray met a custom material the last two run no thread group.
            b.views[RtEffectBindings::kViewCustomHits] = customHits;
            b.views[RtEffectBindings::kViewCustomRows] = customRows;
            for (std::uint32_t row = 0; row < height; row += bandRows) {
                RtCustomBand band{row, std::min(bandRows, height - row), 2, 0};
                band.capacity = width * band.rowCount;
                run_kernel(&band, int(band.rowCount));
                band.phase = 0;
                run_kernel(&band, int(band.rowCount));
                const int passes = materials->dispatch(*gpuPtr, *list, customHits, customRows, band.capacity,
                                                       name + "-materials", cameraPos);
                if (drawCalls) *drawCalls += passes;
                band.phase = 1;
                run_kernel(&band, int(band.rowCount));
            }
        }
        out->ran = true;
        if (second) second->ran = true;
    };
    graph.add_pass(std::move(pass));
    result.valid = true;
    result.out = &img;
    result.out2 = second;
    return result;
}

void RtEffects::note_failure(const std::string& key, const std::string& why, const std::string& said) {
    bool say = false;
    {
        std::lock_guard<std::mutex> lock(failureMutex_);
        failures_[key] = why;
        say = warned_.insert(key + "\n" + (said.empty() ? why : said)).second;
    }
    if (say)
        FA_WARN("render",
                "A ray traced effect ({}) could not run: {}. The frame is drawn without it ({}). Hint: "
                "`factoria call "
                "render.ray_tracing` shows the reason; set render.rayTracing.shadows to \"off\" to silence this.",
                key, why,
                key.find("shadows-tint") != std::string::npos ? "glass keeps a solid shadow"
                                                              : "its raster version stays");
}

void RtEffects::clear_failure(const std::string& key) {
    std::lock_guard<std::mutex> lock(failureMutex_);
    failures_.erase(key);
}

std::string RtEffects::failure() const {
    std::lock_guard<std::mutex> lock(failureMutex_);
    for (const auto& [key, why] : failures_)
        if (!why.empty()) return key + ": " + why;
    return std::string();
}

std::string RtEffects::failure_of(std::string_view effect) const {
    const std::string suffix = "/" + std::string(effect);
    std::lock_guard<std::mutex> lock(failureMutex_);
    for (const auto& [key, why] : failures_)
        if (!why.empty() && key.size() >= suffix.size() &&
            key.compare(key.size() - suffix.size(), suffix.size(), suffix) == 0)
            return key + ": " + why;
    return std::string();
}

void RtEffects::sweep(Gpu& gpu, std::uint64_t serial) {
    if (!gpu.has_device()) return;
    gpu::Device& device = gpu.device();
    for (auto it = images_.begin(); it != images_.end();) {
        RtEffectImage& img = *it->second;
        if (img.lastUsed + 2 < serial) {
            if (img.storage.id) device.destroy_view(img.storage);
            if (img.texture.id) device.destroy_view(img.texture);
            if (img.image.id) device.destroy_image(img.image);
            clear_failure(it->first);
            it = images_.erase(it);
        } else {
            ++it;
        }
    }
    // A kernel no request used for two frames goes (the soft shadows' pack kernel when the setting goes back to hard); a kernel the device
    // refused stays, so it is not tried every frame.
    for (auto it = kernels_.begin(); it != kernels_.end();) {
        if (it->second.state >= 0 && it->second.lastUsed + 2 < serial) {
            if (it->second.shader.id) gpu.destroy_shader(it->second.shader);
            it = kernels_.erase(it);
        } else {
            ++it;
        }
    }
    if (!images_.empty()) return;
    // Nothing asks any more: the records view goes too.
    if (recordsView_.id) device.destroy_view(recordsView_);
    recordsView_ = {};
    recordsBuffer_ = {};
}

void RtEffects::release(Gpu& gpu) {
    {
        std::lock_guard<std::mutex> lock(failureMutex_);
        failures_.clear();
        warned_.clear();  // turned off and on again: the reasons are said again
    }
    if (!gpu.has_device()) {
        images_.clear();
        kernels_.clear();
        recordsView_ = {};
        recordsBuffer_ = {};
        sceneLight_ = {};
        return;
    }
    gpu::Device& device = gpu.device();
    sceneLight_.release(device);
    for (auto& [key, img] : images_) {
        if (img->storage.id) device.destroy_view(img->storage);
        if (img->texture.id) device.destroy_view(img->texture);
        if (img->image.id) device.destroy_image(img->image);
    }
    images_.clear();
    for (auto& [name, k] : kernels_)
        if (k.shader.id) gpu.destroy_shader(k.shader);
    kernels_.clear();
    if (recordsView_.id) device.destroy_view(recordsView_);
    recordsView_ = {};
    recordsBuffer_ = {};
}

}  // namespace fa::render
