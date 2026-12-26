#include "rt_scene_light.h"

#include "rt_effect.h"

namespace fa::render {

namespace {

constexpr int kStrides[4] = {int(sizeof(RtGridLight)), int(sizeof(RtGridTriangle)), int(sizeof(RtGridCell)),
                             int(sizeof(RtGridEntry))};

}  // namespace

void RtSceneLight::declare(gpu::ShaderDesc& d, gpu::Backend backend) {
    const int msl[4] = {9, 10, 11, 14};
    for (int i = 0; i < 4; ++i) {
        gpu::ShaderStorageBufferView& b = d.views[RtEffectBindings::kViewGrid + i].storageBuffer;
        b.stage = gpu::ShaderStage::Compute;
        b.readonly = true;
        b.binding.hlslRegister = std::uint8_t(8 + i);
        b.binding.mslIndex = std::uint8_t(msl[i]);
        b.binding.spirvSet = 0;
        b.binding.spirvBinding = std::uint8_t(16 + i);
    }
    for (int i = 0; i < 2; ++i) {
        gpu::ShaderTextureView& t = d.views[RtEffectBindings::kViewLightAtlas + i].texture;
        t.stage = gpu::ShaderStage::Compute;
        t.imageType = gpu::ImageType::Tex2d;
        t.sampleType = gpu::ImageSampleType::UnfilterableFloat;
        t.binding.hlslRegister = std::uint8_t(12 + i);
        t.binding.mslIndex = std::uint8_t(5 + i);
        t.binding.spirvSet = 0;
        t.binding.spirvBinding = std::uint8_t(20 + i);
    }
    gpu::ShaderUniformBlock& u = d.uniformBlocks[RtEffectBindings::kUniformSceneLight];
    u.stage = gpu::ShaderStage::Compute;
    u.size = std::uint32_t(sizeof(RtSceneLightParams));
    u.binding.hlslRegister = 3;
    u.binding.mslIndex = 5;
    u.binding.spirvSet = 0;
    u.binding.spirvBinding = 22;
    (void)backend;
}

bool RtSceneLight::bind(gpu::Device& device, gpu::Bindings& b, const RtSceneLightFrame& frame) {
    const gpu::Buffer wanted[4] = {frame.lights, frame.triangles, frame.cells, frame.entries};
    for (int i = 0; i < 4; ++i) {
        Stream& s = streams_[i];
        gpu::Buffer buffer = wanted[i];
        if (!buffer.id) {
            if (!s.empty.id) {
                const std::uint32_t zero[32] = {};
                static_assert(sizeof(zero) >= sizeof(RtGridLight));
                gpu::BufferDesc bd{};
                bd.size = std::size_t(kStrides[i]);
                bd.usage.storageBuffer = true;
                bd.data = gpu::Range{zero, std::size_t(kStrides[i])};
                bd.label = "rt empty light grid";
                s.empty = device.make_buffer(bd);
            }
            buffer = s.empty;
        }
        if (!buffer.id) return false;
        if (s.view.id && s.buffer.id != buffer.id) {
            device.destroy_view(s.view);
            s.view = {};
        }
        if (!s.view.id) {
            gpu::ViewDesc vd{};
            vd.storageBuffer.buffer = buffer;
            vd.storageBuffer.structureStride = kStrides[i];
            vd.label = "rt light grid view";
            s.view = device.make_view(vd);
            s.buffer = buffer;
        }
        if (!s.view.id || device.state(s.view) != gpu::ResourceState::Valid) return false;
        b.views[RtEffectBindings::kViewGrid + i] = s.view;
    }
    if ((!frame.lightAtlas.id || !frame.probes.id) && !blankView_.id) {
        const std::uint8_t texel[4] = {255, 255, 255, 255};
        gpu::ImageDesc id{};
        id.type = gpu::ImageType::Tex2d;
        id.width = id.height = 1;
        id.numMipmaps = 1;
        id.sampleCount = 1;
        id.pixelFormat = gpu::PixelFormat::Rgba8;
        id.data.mipLevels[0] = gpu::Range{texel, sizeof texel};
        id.label = "rt blank";
        if (!blank_.id) blank_ = device.make_image(id);
        gpu::ViewDesc vd{};
        vd.texture.image = blank_;
        vd.label = "rt blank view";
        blankView_ = blank_.id ? device.make_view(vd) : gpu::View{};
    }
    b.views[RtEffectBindings::kViewLightAtlas] = frame.lightAtlas.id ? frame.lightAtlas : blankView_;
    b.views[RtEffectBindings::kViewProbes] = frame.probes.id ? frame.probes : blankView_;
    return b.views[RtEffectBindings::kViewLightAtlas].id != 0 && b.views[RtEffectBindings::kViewProbes].id != 0;
}

void RtSceneLight::release(gpu::Device& device) {
    for (Stream& s : streams_) {
        if (s.view.id) device.destroy_view(s.view);
        if (s.empty.id) device.destroy_buffer(s.empty);
        s = Stream{};
    }
    if (blankView_.id) device.destroy_view(blankView_);
    if (blank_.id) device.destroy_image(blank_);
    blankView_ = {};
    blank_ = {};
}

}  // namespace fa::render
