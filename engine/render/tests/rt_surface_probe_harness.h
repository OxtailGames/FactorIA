#pragma once
// The rt_surface_probe kernel against a CPU ray caster (M125; docs/design/ARCHITECTURE_RT_SURFACE.md, "The probe kernel"),
// on any device that traces rays: Metal (rt_surface_probe_tests.cpp), Vulkan (vulkan_raytracing_tests.cpp) and D3D12
// (d3d12_raytracing_tests.cpp). Six panels seen by one camera: rotated and non-uniformly scaled, mirrored, seen from
// behind, textured (mips, normal, metal-rough, occlusion, emissive, a UV scale), nearest-filtered, and skinned (run
// again with morph targets on that panel, with the joints and without them). The CPU
// side shares no code with the shader: it moves normals with the inverse transpose and takes the front face in object
// space, and pixels whose answer depends on an edge are left out.

#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "gpu/device.h"
#include "gpu/sokol_shaders.h"
#include "render_internal.h"
#include "rt_kernels.h"
#include "rt_scene.h"
#include "shaders/rt_skin.glsl.h"

namespace fa::test::surface_probe {

inline constexpr int kWidth = 128, kHeight = 96;
inline constexpr float kCameraZ = 8.0f;
inline constexpr float kHalfX = 0.525f,
                       kHalfY = 0.39375f;  // the half extent of the image one unit in front of the camera
inline constexpr float kConeWidth = 0.02f, kConeSpread = 0.014f;
inline constexpr int kPanels = 6;
enum Panel { kTurned, kMirrored, kBack, kTextured, kNearest, kSkinned };
inline constexpr int kMips = 6;             // of the 32 x 32 base colour texture, one colour per level
inline constexpr int kChecker = 8;          // texels a side of the nearest-filtered texture
inline constexpr float kSkinLift = 0.4f;    // how far the second joint moves the top vertices of the skinned panel,
inline constexpr float kSkinTurn = 25.0f;   // degrees it turns them about X, and
inline constexpr float kSkinSquash = 0.8f;  // its scale on Y: normals go with the cofactor, not with the matrix
inline constexpr std::array<std::uint8_t, 4> kNormalTexel{178, 128, 219, 255};
inline constexpr std::array<std::uint8_t, 4> kMetalRoughTexel{0, 128, 64, 255};
inline constexpr std::array<std::uint8_t, 4> kOcclusionTexel{102, 0, 0, 255};
inline constexpr std::array<std::uint8_t, 4> kEmissiveTexel{128, 64, 255, 255};

inline std::array<std::uint8_t, 4> mip_texel(int level) {
    return {std::uint8_t(40 + 35 * level), std::uint8_t(230 - 30 * level), std::uint8_t(90 + 20 * level),
            std::uint8_t(255 - 25 * level)};
}

inline float srgb_to_linear(float c) { return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }

inline std::vector<render::MeshVertex> quad_vertices() {
    const float corner[4][2] = {{-1, -1}, {1, -1}, {1, 1}, {-1, 1}};
    std::vector<render::MeshVertex> out;
    for (int i = 0; i < 4; ++i) {
        const float x = corner[i][0], y = corner[i][1];
        const Vec3 n = normalize(Vec3{0.3f * x, 0.2f * y, 1.0f});
        render::MeshVertex v{x, y, 0, n.x, n.y, n.z, (x + 1) * 0.5f, (1 - y) * 0.5f};
        const Vec3 t = normalize(Vec3{1.0f, 0.15f * y, 0.0f});
        v.tx = t.x, v.ty = t.y, v.tz = t.z, v.tw = -1.0f;
        v.color = render::pack_vertex_color(0.4f + 0.2f * float(i), 1.0f - 0.2f * float(i), i == 2 ? 0.3f : 0.9f,
                                            1.0f - 0.1f * float(i));
        out.push_back(v);
    }
    return out;
}
inline constexpr std::array<std::uint32_t, 6> kQuadIndices{0, 1, 2, 0, 2, 3};
inline Vec2 quad_uv1(const render::MeshVertex& v) { return {v.u * 0.5f, v.v * 0.25f}; }

inline Mat4 panel_model(int panel) {
    const float x = float(panel % 3 - 1) * 2.7f;
    const float y = panel < 3 ? 1.35f : -1.35f;
    const Mat4 at = Mat4::translate({x, y, 0});
    switch (panel) {
        case kTurned: return at * Mat4::rotate_y_deg(35.0f) * Mat4::scale({1.2f, 0.75f, 1.0f});
        case kMirrored: return at * Mat4::rotate_y_deg(-30.0f) * Mat4::scale({-1.15f, 0.8f, 1.0f});
        case kBack: return at * Mat4::rotate_y_deg(200.0f) * Mat4::scale({1.0f, 0.9f, 1.0f});
        case kTextured: return at * Mat4::rotate_y_deg(25.0f) * Mat4::scale({1.1f, 1.0f, 1.0f});
        default: return at;
    }
}

// The second joint of the skinned panel: its top vertices follow it, the bottom ones stay.
inline Mat4 skin_joint() {
    return Mat4::translate({0, kSkinLift, 0}) * Mat4::rotate_x_deg(kSkinTurn) * Mat4::scale({1, kSkinSquash, 1});
}

// The morph targets of the last panel: deltas of positions, normals and tangents that differ per target and per vertex,
// so a wrong word of the kernel's [target][vertex][position, normal, tangent] layout shows.
enum class Morph { None, Skinned, Alone };  // none; morph targets and joints; morph targets alone
inline constexpr int kMorphTargets = 2;
inline constexpr std::array<float, kMorphTargets> kMorphWeightsOf{0.7f, -0.5f};
inline Vec3 morph_position(int t, int v) { return t == 0 ? Vec3{0, 0, 0.1f * float(v)} : Vec3{0.08f * float(v), 0, 0}; }
inline Vec3 morph_normal(int t, int v) {
    return t == 0 ? Vec3{0.25f * (float(v) - 1.5f), 0.3f, 0} : Vec3{0, -0.2f * float(v), 0.1f};
}
inline Vec3 morph_tangent(int t, int v) {
    return t == 0 ? Vec3{0, 0.15f * float(v), 0.2f} : Vec3{-0.1f * float(v), 0, -0.15f * (float(v) - 1.0f)};
}

inline std::shared_ptr<render::MorphData> quad_morph() {
    auto d = std::make_shared<render::MorphData>();
    d->targets = kMorphTargets;
    d->vertices = 4;
    d->hasNormals = d->hasTangents = true;
    const auto push = [](std::vector<float>& to, Vec3 v) { to.insert(to.end(), {v.x, v.y, v.z}); };
    for (int t = 0; t < kMorphTargets; ++t)
        for (int v = 0; v < 4; ++v) {
            push(d->positions, morph_position(t, v));
            push(d->normals, morph_normal(t, v));
            push(d->tangents, morph_tangent(t, v));
        }
    return d;
}

// ---- the GPU side ------------------------------------------------------------------------------------------------

struct Params {
    float origin[4], right[4], up[4], forward[4], image[4], options[4];
};
static_assert(sizeof(Params) == 96);

inline gpu::ShaderDesc probe_desc(const rt_kernels::RtKernel& k, gpu::Backend backend) {
    using namespace gpu;
    ShaderDesc d;
    d.label = "rt_surface_probe";
    if (backend == Backend::Metal) {
        d.computeFunc.source = k.msl.data();
        d.computeFunc.entry = "rt_surface_probe";
        d.mtlThreadsPerThreadgroup[0] = 8;
        d.mtlThreadsPerThreadgroup[1] = 8;
        d.mtlThreadsPerThreadgroup[2] = 1;
    } else {
        const std::span<const std::uint8_t> blob = backend == Backend::Vulkan ? k.spirv : k.dxil;
        d.computeFunc.bytecode = Range{blob.data(), blob.size()};
    }
    d.usesRayQuery = true;
    d.usesTextureTable = true;
    d.accelStructures[0].stage = ShaderStage::Compute;  // t0 / binding 0 / buffer(0)
    d.uniformBlocks[0].stage = ShaderStage::Compute;    // b0 / binding 2 / buffer(1)
    d.uniformBlocks[0].size = sizeof(Params);
    d.uniformBlocks[0].binding.mslIndex = 1;
    d.uniformBlocks[0].binding.spirvBinding = 2;
    auto buffer = [&](int slot, int reg, int msl, int vk, bool written) {
        ShaderStorageBufferView& b = d.views[slot].storageBuffer;
        b.stage = ShaderStage::Compute;
        b.readonly = !written;
        b.binding.hlslRegister = std::uint8_t(reg);
        b.binding.mslIndex = std::uint8_t(msl);
        b.binding.spirvBinding = std::uint8_t(vk);
    };
    buffer(0, 0, 11, 1, true);    // the output, u0
    buffer(1, 2, 8, 4, false);    // the instance records, t2
    buffer(2, 6, 12, 10, false);  // the geometry, t6
    buffer(3, 7, 13, 11, false);  // the surface records, t7
    if (backend != Backend::Metal) {
        for (int i = 0; i < 4; ++i) {  // s0 to s3 / bindings 12 to 15; the MSL has them as constants
            d.samplers[i].stage = ShaderStage::Compute;
            d.samplers[i].samplerType = SamplerType::Filtering;
            d.samplers[i].binding.hlslRegister = std::uint8_t(i);
            d.samplers[i].binding.spirvBinding = std::uint8_t(12 + i);
        }
    }
    return d;
}

struct Scene {
    gpu::Device& dev;
    Morph morph = Morph::None;
    MorphWeights weights;
    render::RtScene rt;
    gpu::Pipeline skin{}, pipeline{};
    gpu::Shader skinShader{}, shader{};
    std::array<gpu::Sampler, 4> samplers{};
    std::vector<std::unique_ptr<render::MeshAsset>> meshes;
    std::vector<std::unique_ptr<render::TextureAsset>> textures;
    std::array<MeshRenderer, kPanels> renderers{};
    std::vector<render::MeshItem> items;
    Animator animator;
    gpu::Buffer out{}, params{};
    gpu::View outView{};

    Scene(gpu::Device& device, Morph variant) : dev(device), morph(variant) {}

    gpu::Buffer buffer(const void* data, std::size_t bytes, bool vertex, bool storage, const char* label) {
        gpu::BufferDesc d;
        d.size = bytes;
        d.usage.vertexBuffer = vertex;
        d.usage.indexBuffer = !vertex;
        d.usage.storageBuffer = storage;
        d.usage.accelBuildInput = true;
        d.usage.copySrc = true;
        d.data = gpu::Range{data, bytes};
        d.label = label;
        const gpu::Buffer b = dev.make_buffer(d);
        REQUIRE(dev.state(b) == gpu::ResourceState::Valid);
        return b;
    }

    render::MeshAsset* mesh(const char* key, int panel) {
        const std::vector<render::MeshVertex> verts = quad_vertices();
        auto m = std::make_unique<render::MeshAsset>();
        m->key = key;
        render::SubMesh part;
        const bool morphed = panel == kSkinned && morph != Morph::None;
        const bool skinned = panel == kSkinned && morph != Morph::Alone;
        part.vb =
            buffer(verts.data(), verts.size() * sizeof(render::MeshVertex), true, panel == kSkinned, "probe vertices");
        part.ib = buffer(kQuadIndices.data(), sizeof(kQuadIndices), false, false, "probe indices");
        part.vertexCount = 4;
        part.indexCount = 6;
        std::vector<Vec2> uv1;
        for (const render::MeshVertex& v : verts) uv1.push_back(quad_uv1(v));
        part.uv1Vb = buffer(uv1.data(), uv1.size() * sizeof(Vec2), true, false, "probe uv1");
        if (skinned) {
            std::array<render::SkinVertex, 4> influences{};
            for (int i = 0; i < 4; ++i)
                render::set_skin_influence(influences[std::size_t(i)], 0, verts[std::size_t(i)].py > 0 ? 1 : 0, 1.0f);
            part.skinVb = buffer(influences.data(), sizeof(influences), true, true, "probe influences");
            part.skin = 0;
            part.skinJoints = 2;
            part.bmin = {-1, -1, -0.1f};
            part.bmax = {1, 1.5f, 0.5f};
        }
        if (morphed) {
            part.morph = quad_morph();
            part.morphTargets = kMorphTargets;
            part.morphMaxDelta = 0.3f;
            part.morphView.id = 1;  // a stand-in: the ray scene only checks that the draw has a delta image
        }
        m->parts.push_back(part);
        meshes.push_back(std::move(m));
        return meshes.back().get();
    }

    // A texture of `size` texels a side with `levels` mips, texel(level, x, y) giving its bytes.
    template <class Texel>
    render::TextureAsset* texture(int size, int levels, const Texel& texel) {
        std::vector<std::vector<std::uint8_t>> data(static_cast<std::size_t>(levels));
        gpu::ImageDesc id;
        id.width = size;
        id.height = size;
        id.numMipmaps = levels;
        id.pixelFormat = gpu::PixelFormat::Rgba8;
        for (int level = 0; level < levels; ++level) {
            const int side = std::max(1, size >> level);
            std::vector<std::uint8_t>& bytes = data[std::size_t(level)];
            for (int y = 0; y < side; ++y)
                for (int x = 0; x < side; ++x) {
                    const std::array<std::uint8_t, 4> t = texel(level, x, y);
                    bytes.insert(bytes.end(), t.begin(), t.end());
                }
            id.data.mipLevels[level] = gpu::Range{bytes.data(), bytes.size()};
        }
        id.label = "probe texture";
        auto t = std::make_unique<render::TextureAsset>();
        t->image = dev.make_image(id);
        gpu::ViewDesc vd;
        vd.texture.image = t->image;
        vd.label = "probe texture view";
        t->view = dev.make_view(vd);
        t->width = size;
        t->height = size;
        REQUIRE(dev.state(t->view) == gpu::ResourceState::Valid);
        textures.push_back(std::move(t));
        return textures.back().get();
    }

    render::TextureAsset* base = nullptr;  // the textured panel's base colour

    void build() {
        {
            gpu::PipelineDesc pd;
            pd.compute = true;
            skinShader = dev.make_shader(gpu::generated_shader_desc(dev, &rt_skin_rt_skin_shader_desc));
            pd.shader = skinShader;
            pd.label = "probe rt skin";
            skin = dev.make_pipeline(pd);
            REQUIRE(dev.state(skin) == gpu::ResourceState::Valid);
            rt.skinKernel = [this] { return skin; };
        }
        animator.palette = {Mat4::identity(), skin_joint()};

        base = texture(32, kMips, [](int level, int, int) { return mip_texel(level); });
        const auto flat = [this](std::array<std::uint8_t, 4> t) {
            return texture(4, 1, [t](int, int, int) { return t; });
        };
        render::TextureAsset* checker = texture(kChecker, 1, [](int, int x, int y) {
            return std::array<std::uint8_t, 4>{std::uint8_t(x * 32), std::uint8_t(y * 32), 128, 255};
        });

        const std::array<const char*, kPanels> keys{"turned", "mirrored", "back", "textured", "nearest", "skinned"};
        for (int p = 0; p < kPanels; ++p) {
            render::MeshAsset* m = mesh(keys[std::size_t(p)], p);
            MeshRenderer& mr = renderers[std::size_t(p)];
            mr.color = Color{1, 1, 1, 1};
            mr.roughness = 0.8f;
            mr.metallic = 0.5f;
            render::SubMesh& part = m->parts[0];
            if (p == kTextured) {
                part.texture = base;
                part.normalTex = flat(kNormalTexel);
                part.mrTex = flat(kMetalRoughTexel);
                part.occlusionTex = flat(kOcclusionTexel);
                part.occlusionStrength = 0.75f;
                part.emissiveTex = flat(kEmissiveTexel);
                part.emissiveFactor = Color{1, 1, 1, 1};
                part.alphaClip = true;
                part.alphaCutoff = 0.3f;
                mr.emissiveStrength = 2.0f;
                mr.uvScale = {1.5f, 1.25f};
            }
            if (p == kNearest) {
                part.texture = checker;
                mr.filter = MeshFilter::Nearest;
                mr.uvScale = {2.0f, 2.0f};
            }
            render::MeshItem mi;
            mi.mesh = m;
            mi.mr = &mr;
            mi.model = panel_model(p);
            mi.entity = Entity{std::uint32_t(p + 1), 1};
            if (p == kSkinned && morph != Morph::Alone) mi.anim = &animator;
            if (p == kSkinned && morph != Morph::None) {
                weights.weights = {kMorphWeightsOf[0], kMorphWeightsOf[1]};
                mi.morph = true;
                mi.morphW = &weights;
            }
            items.push_back(mi);
        }

        std::string why;
        REQUIRE_MESSAGE(dev.texture_table_supported(&why), why);
        rt.set_surfaces(true);
        REQUIRE(rt.configure(&dev, true, 100));

        const rt_kernels::RtKernel* kernel = rt_kernels::find_rt_kernel("rt_surface_probe");
        REQUIRE(kernel != nullptr);
        if (dev.backend() != gpu::Backend::Metal) {
            REQUIRE_MESSAGE(
                (dev.backend() == gpu::Backend::Vulkan ? !kernel->spirv.empty() : !kernel->dxil.empty()),
                "rt_surface_probe.rt.h has no DXIL and SPIR-V yet: commit the CI artifact rt-shader-headers");
        }
        shader = dev.make_shader(probe_desc(*kernel, dev.backend()));
        REQUIRE(dev.state(shader) == gpu::ResourceState::Valid);
        gpu::PipelineDesc pd;
        pd.compute = true;
        pd.shader = shader;
        pd.label = "rt_surface_probe";
        pipeline = dev.make_pipeline(pd);
        REQUIRE(dev.state(pipeline) == gpu::ResourceState::Valid);
        if (dev.backend() != gpu::Backend::Metal) {
            for (int i = 0; i < 4; ++i) {  // linear repeat, nearest repeat, linear clamp, nearest clamp
                gpu::SamplerDesc sd;
                const gpu::Filter f = (i & 1) ? gpu::Filter::Nearest : gpu::Filter::Linear;
                const gpu::Wrap w = i >= 2 ? gpu::Wrap::ClampToEdge : gpu::Wrap::Repeat;
                sd.minFilter = f, sd.magFilter = f, sd.mipmapFilter = f;
                sd.wrapU = w, sd.wrapV = w, sd.wrapW = w;
                samplers[std::size_t(i)] = dev.make_sampler(sd);
            }
        }
        gpu::BufferDesc od;
        od.size = std::size_t(kWidth) * kHeight * 4 * sizeof(float);
        od.usage.storageBuffer = true;
        od.usage.copySrc = true;
        od.label = "probe out";
        out = dev.make_buffer(od);
        gpu::ViewDesc ov;
        ov.storageBuffer.buffer = out;
        ov.storageBuffer.structureStride = 4 * sizeof(float);
        outView = dev.make_view(ov);
        REQUIRE(dev.state(outView) == gpu::ResourceState::Valid);
    }

    // `stride`: the element of the HLSL StructuredBuffer (Direct3D 12 needs it: without one the view is a raw one).
    gpu::View storage_view(gpu::Buffer b, std::size_t stride) {
        gpu::ViewDesc vd;
        vd.storageBuffer.buffer = b;
        vd.storageBuffer.structureStride = int(stride);
        return dev.make_view(vd);
    }

    // One frame of the ray tracing scene as the renderer drives it (the records are written every frame), with the
    // kernel dispatched after it: `attribute` of every pixel goes into `into`. Submitted, not waited for.
    void frame(int attribute, gpu::View into) {
        rt.begin_frame(true, [this] { dev.commit(); });
        rt.collect(items, {}, {0, 0, kCameraZ}, true);
        gpu::CommandList& list = dev.begin_commands("probe");
        rt.record(list);
        REQUIRE(rt.instance_count() == kPanels);
        CHECK(rt.stats().morphedInstances == (morph == Morph::None ? 0u : 1u));
        REQUIRE(rt.tlas().valid());
        const render::RtSurfaces& surfaces = rt.surfaces();
        REQUIRE(surfaces.geometry_buffer().id != 0);
        REQUIRE(surfaces.records_buffer().id != 0);
        CHECK(surfaces.texture_views().size() >= 6);
        const gpu::View recordsView = storage_view(rt.records_buffer(), sizeof(render::RtInstanceRecord));
        const gpu::View geometryView = storage_view(surfaces.geometry_buffer(), sizeof(std::uint32_t));
        const gpu::View surfaceView = storage_view(surfaces.records_buffer(), sizeof(render::RtSurfaceRecord));
        const Params p{{0, 0, kCameraZ, kConeWidth},
                       {kHalfX, 0, 0, kConeSpread},
                       {0, kHalfY, 0, 0},
                       {0, 0, -1, 0},
                       {float(kWidth), float(kHeight), float(attribute), 255.0f},
                       {1, 0, 0, 0}};  // every geometry opaque: the alpha-tested panel is hit too
        list.begin_compute_pass("probe");
        list.set_pipeline(pipeline);
        gpu::Bindings b;
        b.views[0] = into;
        b.views[1] = recordsView;
        b.views[2] = geometryView;
        b.views[3] = surfaceView;
        for (std::size_t i = 0; i < samplers.size(); ++i) b.samplers[i] = samplers[i];
        b.accelStructures[0] = rt.tlas();
        list.set_bindings(b);
        list.set_uniforms(0, gpu::Range{&p, sizeof p});
        list.use_texture_table(surfaces.texture_views());
        list.dispatch((kWidth + 7) / 8, (kHeight + 7) / 8, 1);
        list.end_pass();
        dev.submit(list);
        dev.commit();
        dev.destroy_view(recordsView);
        dev.destroy_view(geometryView);
        dev.destroy_view(surfaceView);
    }

    std::vector<float> read(gpu::Buffer b) {
        std::vector<std::uint8_t> raw;
        const auto result = dev.read_buffer(b, 0, std::size_t(kWidth) * kHeight * 4 * sizeof(float), raw);
        REQUIRE_MESSAGE(result, (result ? "" : result.error().message));
        std::vector<float> values(raw.size() / sizeof(float));
        std::memcpy(values.data(), raw.data(), raw.size());
        return values;
    }

    // 4 floats per pixel for each attribute.
    std::vector<std::vector<float>> run(int attributes) {
        std::vector<std::vector<float>> results;
        for (int attribute = 0; attribute < attributes; ++attribute) {
            frame(attribute, outView);
            results.push_back(read(out));
        }
        return results;
    }

    // A hot reload with a frame in flight: the base colour texture gets a new image (white) the way
    // Assets::load_texture replaces one, right after a frame that samples the old one was submitted. Returns the albedo
    // of that frame and of the next one.
    std::array<std::vector<float>, 2> reload_base_texture() {
        gpu::BufferDesc od;
        od.size = std::size_t(kWidth) * kHeight * 4 * sizeof(float);
        od.usage.storageBuffer = true;
        od.usage.copySrc = true;
        od.label = "probe out after the reload";
        const gpu::Buffer second = dev.make_buffer(od);
        const gpu::View secondView = storage_view(second, 4 * sizeof(float));
        const std::uint32_t before = dev.texture_table_index(base->view);
        frame(7, outView);
        dev.destroy_view(base->view);
        dev.destroy_image(base->image);
        render::TextureAsset* white =
            texture(4, 1, [](int, int, int) { return std::array<std::uint8_t, 4>{255, 255, 255, 255}; });
        base->view = white->view;
        base->image = white->image;
        base->width = base->height = 4;
        textures.pop_back();  // `base` owns them now
        frame(7, secondView);
        // The old slot may still be read by the first frame: the new image has another.
        CHECK(dev.texture_table_index(base->view) != before);
        const std::array<std::vector<float>, 2> albedo{read(out), read(second)};
        dev.destroy_view(secondView);
        dev.destroy_buffer(second);
        return albedo;
    }

    void release() {
        rt.release();
        dev.destroy_view(outView);
        dev.destroy_buffer(out);
        for (gpu::Sampler s : samplers)
            if (s.id) dev.destroy_sampler(s);
        dev.destroy_pipeline(pipeline);
        dev.destroy_shader(shader);
        dev.destroy_pipeline(skin);
        dev.destroy_shader(skinShader);
        for (auto& t : textures) {
            dev.destroy_view(t->view);
            dev.destroy_image(t->image);
        }
        for (auto& m : meshes)
            for (render::SubMesh& part : m->parts)
                for (gpu::Buffer b : {part.vb, part.ib, part.uv1Vb, part.skinVb})
                    if (b.id) dev.destroy_buffer(b);
        dev.commit();
    }
};

// ---- the CPU side ------------------------------------------------------------------------------------------------

inline constexpr int kAttributes = 12;
using Attributes = std::array<std::array<float, 4>, kAttributes>;

struct Triangle {
    int panel = 0, prim = 0;
    Vec3 object[3], world[3];
    render::MeshVertex v[3];
};

inline std::vector<Triangle> triangles(Morph morph) {
    const std::vector<render::MeshVertex> verts = quad_vertices();
    std::vector<Triangle> out;
    for (int panel = 0; panel < kPanels; ++panel) {
        const Mat4 model = panel_model(panel);
        for (int prim = 0; prim < 2; ++prim) {
            Triangle t;
            t.panel = panel;
            t.prim = prim;
            for (int k = 0; k < 3; ++k) {
                t.v[k] = verts[kQuadIndices[std::size_t(prim * 3 + k)]];
                Vec3 p{t.v[k].px, t.v[k].py, t.v[k].pz};
                const bool top = p.y > 0;  // the joint a vertex follows is chosen on its base shape
                if (panel == kSkinned && morph != Morph::None) {
                    const int vertex = int(kQuadIndices[std::size_t(prim * 3 + k)]);
                    render::MeshVertex& m = t.v[k];
                    for (int target = 0; target < kMorphTargets; ++target) {
                        const float amount = kMorphWeightsOf[std::size_t(target)];
                        p = p + morph_position(target, vertex) * amount;
                        const Vec3 n = morph_normal(target, vertex) * amount,
                                   along = morph_tangent(target, vertex) * amount;
                        m.nx += n.x, m.ny += n.y, m.nz += n.z;
                        m.tx += along.x, m.ty += along.y, m.tz += along.z;
                    }
                }
                if (panel == kSkinned && morph != Morph::Alone && top) {
                    const Mat4 joint = skin_joint(), back = joint.inverse();
                    p = joint.transform_point(p);
                    // The cofactor of the joint: its determinant (the squash) times the inverse transpose.
                    render::MeshVertex& m = t.v[k];
                    const Vec3 n{m.nx, m.ny, m.nz};
                    m.nx = kSkinSquash * dot(back.transform_dir({1, 0, 0}), n);
                    m.ny = kSkinSquash * dot(back.transform_dir({0, 1, 0}), n);
                    m.nz = kSkinSquash * dot(back.transform_dir({0, 0, 1}), n);
                    const Vec3 tangent = joint.transform_dir({m.tx, m.ty, m.tz});
                    m.tx = tangent.x, m.ty = tangent.y, m.tz = tangent.z;
                }
                t.object[k] = p;
                t.world[k] = model.transform_point(p);
            }
            out.push_back(t);
        }
    }
    return out;
}

// The nearest triangle along the ray (Moller-Trumbore, both sides); `grow` > 0 makes every triangle a little bigger.
inline int nearest(const std::vector<Triangle>& tris, Vec3 origin, Vec3 dir, float grow, float& t, float& u, float& v) {
    int found = -1;
    t = 1.0e30f;
    for (std::size_t i = 0; i < tris.size(); ++i) {
        const Vec3 e1 = tris[i].world[1] - tris[i].world[0], e2 = tris[i].world[2] - tris[i].world[0];
        const Vec3 p = cross(dir, e2);
        const float det = dot(e1, p);
        if (std::fabs(det) < 1e-9f) continue;
        const Vec3 s = origin - tris[i].world[0];
        const float bu = dot(s, p) / det;
        const Vec3 q = cross(s, e1);
        const float bv = dot(dir, q) / det;
        const float bt = dot(e2, q) / det;
        if (bu < -grow || bv < -grow || bu + bv > 1.0f + grow || bt < 0.001f || bt >= t) continue;
        found = int(i), t = bt, u = bu, v = bv;
    }
    return found;
}

// What the kernel should write for every attribute at one hit; false: the pixel depends on a texel edge.
inline bool shade(const Triangle& tri, Vec3 dir, float t, float u, float v, Attributes& a) {
    const float w[3] = {1.0f - u - v, u, v};
    const Mat4 model = panel_model(tri.panel);
    const Mat4 toObject = model.inverse();
    const Vec3 ax = model.transform_dir({1, 0, 0}), ay = model.transform_dir({0, 1, 0}),
               az = model.transform_dir({0, 0, 1});
    const bool mirrored = dot(ax, cross(ay, az)) < 0.0f;
    // A normal goes with the inverse transpose.
    const auto normal_to_world = [&](Vec3 n) {
        return Vec3{toObject.transform_dir({1, 0, 0}).x * n.x + toObject.transform_dir({1, 0, 0}).y * n.y +
                        toObject.transform_dir({1, 0, 0}).z * n.z,
                    toObject.transform_dir({0, 1, 0}).x * n.x + toObject.transform_dir({0, 1, 0}).y * n.y +
                        toObject.transform_dir({0, 1, 0}).z * n.z,
                    toObject.transform_dir({0, 0, 1}).x * n.x + toObject.transform_dir({0, 0, 1}).y * n.y +
                        toObject.transform_dir({0, 0, 1}).z * n.z};
    };
    const Vec3 faceObject = cross(tri.object[1] - tri.object[0], tri.object[2] - tri.object[0]);
    const Vec3 face = normalize(normal_to_world(faceObject));
    const bool front = dot(faceObject, toObject.transform_dir(dir)) <= 0.0f;

    Vec3 position{}, objectNormal{}, objectTangent{};
    float uv[2] = {0, 0}, uv1[2] = {0, 0}, color[4] = {0, 0, 0, 0}, handed = 0;
    float uvCorner[3][2];
    const bool textured = tri.panel == kTextured, nearestTexture = tri.panel == kNearest;
    const float scaleU = textured ? 1.5f : nearestTexture ? 2.0f : 1.0f;
    const float scaleV = textured ? 1.25f : nearestTexture ? 2.0f : 1.0f;
    for (int k = 0; k < 3; ++k) {
        const render::MeshVertex& m = tri.v[k];
        position = position + tri.world[k] * w[k];
        objectNormal = objectNormal + Vec3{m.nx, m.ny, m.nz} * w[k];
        objectTangent = objectTangent + Vec3{m.tx, m.ty, m.tz} * w[k];
        handed += m.tw * w[k];
        uvCorner[k][0] = m.u * scaleU, uvCorner[k][1] = m.v * scaleV;
        uv[0] += uvCorner[k][0] * w[k], uv[1] += uvCorner[k][1] * w[k];
        const Vec2 second = quad_uv1(m);
        uv1[0] += second.x * w[k], uv1[1] += second.y * w[k];
        for (int c = 0; c < 4; ++c) color[c] += float((m.color >> (8 * c)) & 255) / 255.0f * w[k];
    }
    Vec3 n = normalize(normal_to_world(objectNormal));
    const Vec3 along = model.transform_dir(objectTangent);
    const Vec3 tangent = normalize(along - n * dot(n, along));
    const Vec3 bitangent = cross(n, tangent) * (handed * (mirrored ? -1.0f : 1.0f) < 0.0f ? -1.0f : 1.0f);

    const float e1[2] = {uvCorner[1][0] - uvCorner[0][0], uvCorner[1][1] - uvCorner[0][1]};
    const float e2[2] = {uvCorner[2][0] - uvCorner[0][0], uvCorner[2][1] - uvCorner[0][1]};
    const float uvArea = std::fabs(e1[0] * e2[1] - e1[1] * e2[0]);
    const float worldArea = length(cross(tri.world[1] - tri.world[0], tri.world[2] - tri.world[0]));
    const float width = kConeWidth + kConeSpread * t;
    const float lod =
        0.5f * std::log2(uvArea / worldArea) + std::log2(width / std::max(std::fabs(dot(face, dir)), 0.0625f));

    float albedo[3] = {color[0], color[1], color[2]}, alpha = color[3];
    float roughness = 0.8f, metalness = 0.5f, occlusion = 1.0f, cutoff = 0.0f;
    float emissive[3] = {0, 0, 0};
    if (textured) {
        const float level = std::clamp(lod + 5.0f, 0.0f, float(kMips - 1));  // log2 of 32 texels
        const int low = int(level), high = std::min(low + 1, kMips - 1);
        const float blend = level - float(low);
        float texel[4];
        for (int c = 0; c < 4; ++c)
            texel[c] =
                (float(mip_texel(low)[std::size_t(c)]) * (1 - blend) + float(mip_texel(high)[std::size_t(c)]) * blend) /
                255.0f;
        for (int c = 0; c < 3; ++c) albedo[c] *= srgb_to_linear(texel[c]);
        alpha *= texel[3];
        roughness *= float(kMetalRoughTexel[1]) / 255.0f;
        metalness *= float(kMetalRoughTexel[2]) / 255.0f;
        occlusion = 1.0f + 0.75f * (float(kOcclusionTexel[0]) / 255.0f - 1.0f);
        cutoff = 0.3f;
        for (int c = 0; c < 3; ++c) emissive[c] = 2.0f * srgb_to_linear(float(kEmissiveTexel[std::size_t(c)]) / 255.0f);
    }
    if (nearestTexture) {
        const float x = (uv[0] - std::floor(uv[0])) * kChecker, y = (uv[1] - std::floor(uv[1])) * kChecker;
        if (std::fabs(x - std::round(x)) < 0.02f || std::fabs(y - std::round(y)) < 0.02f) return false;
        albedo[0] *= srgb_to_linear(float(int(x) * 32) / 255.0f);
        albedo[1] *= srgb_to_linear(float(int(y) * 32) / 255.0f);
        albedo[2] *= srgb_to_linear(128.0f / 255.0f);
    }
    Vec3 shading = n;
    if (textured) {
        const Vec3 m{float(kNormalTexel[0]) / 255.0f * 2 - 1, float(kNormalTexel[1]) / 255.0f * 2 - 1,
                     float(kNormalTexel[2]) / 255.0f * 2 - 1};
        shading = normalize(tangent * m.x + bitangent * m.y + n * m.z);
    }
    const Vec3 geom = front ? face : face * -1.0f;
    const Vec3 finalNormal = front ? shading : shading * -1.0f;
    const float side = dot(cross(shading, tangent), bitangent) < 0.0f ? -1.0f : 1.0f;

    a[0] = {float(tri.panel), float(tri.prim), t, front ? 1.0f : 0.0f};
    a[1] = {position.x, position.y, position.z, 1.0f};
    a[2] = {geom.x, geom.y, geom.z, 0};
    a[3] = {finalNormal.x, finalNormal.y, finalNormal.z, 0};
    a[4] = {tangent.x, tangent.y, tangent.z, side};
    a[5] = {uv[0], uv[1], uv1[0], uv1[1]};
    a[6] = {color[0], color[1], color[2], color[3]};
    a[7] = {albedo[0], albedo[1], albedo[2], alpha};
    a[8] = {roughness, metalness, occlusion, 0};
    a[9] = {emissive[0], emissive[1], emissive[2], cutoff};
    a[10] = {lod, u, v, 0};
    a[11] = {bitangent.x, bitangent.y, bitangent.z, 0};
    return true;
}

// The kernel's images against the CPU's answers, on `dev` (a device that traces rays and has the texture table).
inline void check(gpu::Device& dev, Morph morph) {
    Scene scene(dev, morph);
    scene.build();
    const std::vector<std::vector<float>> got = scene.run(kAttributes);
    const std::vector<Triangle> tris = triangles(morph);
    const std::array<const char*, kAttributes> names{"record, primitive, t, front",
                                                     "position",
                                                     "face normal",
                                                     "normal",
                                                     "tangent",
                                                     "uv",
                                                     "vertex colour",
                                                     "albedo and alpha",
                                                     "roughness, metalness, occlusion",
                                                     "emissive and cutoff",
                                                     "mip level and barycentrics",
                                                     "bitangent"};
    // Absolute tolerances: the interpolation of 32-bit floats, and for what a sampler filtered its 8 bits of weight.
    const std::array<float, kAttributes> tolerance{2e-3f, 2e-3f, 2e-3f, 5e-3f, 2e-3f, 2e-3f,
                                                   2e-3f, 8e-3f, 4e-3f, 8e-3f, 8e-3f, 2e-3f};
    std::array<int, kAttributes> bad{};
    std::array<std::string, kAttributes> first;
    std::array<int, kPanels> seen{};
    int misses = 0;
    for (int y = 0; y < kHeight; ++y)
        for (int x = 0; x < kWidth; ++x) {
            const float ax = (float(x) + 0.5f) / kWidth * 2.0f - 1.0f, ay = (float(y) + 0.5f) / kHeight * 2.0f - 1.0f;
            const Vec3 origin{0, 0, kCameraZ};
            const Vec3 dir = normalize(Vec3{kHalfX * ax, -kHalfY * ay, -1.0f});
            float t = 0, u = 0, v = 0, tg = 0, ug = 0, vg = 0;
            const int grown = nearest(tris, origin, dir, 2e-3f, tg, ug, vg);
            const int shrunk = nearest(tris, origin, dir, -2e-3f, t, u, v);
            if (grown != shrunk) continue;  // on an edge
            const std::size_t at = (std::size_t(y) * kWidth + std::size_t(x)) * 4;
            Attributes want{};
            if (shrunk < 0) {
                for (auto& w : want) w = {-1, -1, -1, -1};
                ++misses;
            } else {
                nearest(tris, origin, dir, 0.0f, t, u, v);
                if (!shade(tris[std::size_t(shrunk)], dir, t, u, v, want)) continue;
                ++seen[std::size_t(tris[std::size_t(shrunk)].panel)];
            }
            for (int i = 0; i < kAttributes; ++i) {
                const float* g = &got[std::size_t(i)][at];
                bool same = true;
                for (int c = 0; c < 4; ++c)
                    same = same && std::fabs(g[c] - want[std::size_t(i)][std::size_t(c)]) <= tolerance[std::size_t(i)];
                if (same) continue;
                if (bad[std::size_t(i)]++ == 0) {
                    first[std::size_t(i)] = "pixel (" + std::to_string(x) + ", " + std::to_string(y) + ") panel " +
                                            std::to_string(shrunk < 0 ? -1 : tris[std::size_t(shrunk)].panel) + ":";
                    for (int c = 0; c < 4; ++c)
                        first[std::size_t(i)] +=
                            " " + std::to_string(g[c]) + "/" + std::to_string(want[std::size_t(i)][std::size_t(c)]);
                }
            }
        }
    for (int i = 0; i < kAttributes; ++i) {
        INFO(names[std::size_t(i)], " (got/expected) ", first[std::size_t(i)]);
        CHECK(bad[std::size_t(i)] == 0);
    }
    // The comparison looked at every panel and at the background.
    for (int p = 0; p < kPanels; ++p) {
        CAPTURE(p);
        CHECK(seen[std::size_t(p)] > 300);
    }
    CHECK(misses > 1000);
    // Attribute 7 across a hot reload: the frame in flight reads the old image, the next one the new (white: the albedo
    // of the textured panel is then its vertex colour), and nothing else changes.
    const std::array<std::vector<float>, 2> reloaded = scene.reload_base_texture();
    int kept = 0, replaced = 0, texturedPixels = 0;
    for (std::size_t at = 0; at < got[0].size(); at += 4) {
        const bool textured = got[0][at] == float(kTextured);
        texturedPixels += textured ? 1 : 0;
        for (int c = 0; c < 4; ++c) {
            kept += std::fabs(reloaded[0][at + std::size_t(c)] - got[7][at + std::size_t(c)]) > 1e-5f ? 1 : 0;
            const float want = textured ? got[6][at + std::size_t(c)] : got[7][at + std::size_t(c)];
            replaced += std::fabs(reloaded[1][at + std::size_t(c)] - want) > 2e-3f ? 1 : 0;
        }
    }
    CHECK(texturedPixels > 300);
    CHECK(kept == 0);
    CHECK(replaced == 0);
    scene.release();
}

inline void check(gpu::Device& dev) {
    {
        INFO("no morph targets");
        check(dev, Morph::None);
    }
    {
        INFO("the skinned panel with morph targets");
        check(dev, Morph::Skinned);
    }
    {
        INFO("the last panel with morph targets and no joints");
        check(dev, Morph::Alone);
    }
}

}  // namespace fa::test::surface_probe
