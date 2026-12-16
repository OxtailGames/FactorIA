#include "renderer_ocean_fft.h"

#include <algorithm>
#include <cmath>

#include "fa/core/log.h"

#include "gpu/sokol_shaders.h"
#include "render_features.h"
#include "shader_cache.h"
#include "shaders/ocean_fft.glsl.h"

namespace fa::render {

bool OceanFft::make_shaders(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    const gpu::ShaderDesc descs[2] = {gpu::generated_shader_desc(device, ocean_fft_rows_shader_desc),
                                      gpu::generated_shader_desc(device, ocean_fft_cols_shader_desc)};
    const char* labels[2] = {"ocean_fft_rows", "ocean_fft_cols"};
    gpu::Shader made[2]{};
    bool ok = true;
    for (int i = 0; i < 2; ++i) {
        made[i] = make_shader(device, descs[i], labels[i]);
        ok = ok && made[i].id && device.state(made[i]) == gpu::ResourceState::Valid;
    }
    if (!ok) {
        for (gpu::Shader& s : made)
            if (s.id) gpu.destroy_shader(s);
        why_ = "the FFT programs were refused by this graphics driver (see the sokol log lines above)";
        return false;
    }
    rows_ = made[0];
    cols_ = made[1];
    return true;
}

void OceanFft::free_tile(Gpu& gpu) {
    gpu::Device& device = gpu.device();
    if (view_.id) device.destroy_view(view_);
    if (storageView_.id) device.destroy_view(storageView_);
    if (image_.id) device.destroy_image(image_);
    if (bufferView_.id) device.destroy_view(bufferView_);
    if (buffer_.id) device.destroy_buffer(buffer_);
    view_ = storageView_ = bufferView_ = {};
    image_ = {};
    buffer_ = {};
    n_ = 0;
}

bool OceanFft::make_tile(Gpu& gpu, int n) {
    gpu::Device& device = gpu.device();
    free_tile(gpu);
    gpu::BufferDesc bd{};
    // Four fields of n x n complex values (two floats each) between the two passes.
    bd.size = std::size_t(n) * std::size_t(n) * 4u * 8u;
    bd.usage.storageBuffer = true;
    bd.usage.copyDst =
        true;  // sokol: a storage buffer with no initial data is made with copy_dst (the shader fills it)
    bd.label = "ocean fft mid";
    buffer_ = device.make_buffer(bd);
    gpu::ViewDesc vd{};
    vd.storageBuffer.buffer = buffer_;
    vd.label = "ocean fft mid view";
    bufferView_ = buffer_.id ? device.make_view(vd) : gpu::View{};
    gpu::ImageDesc id{};
    id.type = gpu::ImageType::Tex2d;
    id.width = n;
    id.height = 2 * n;
    id.numMipmaps = 1;
    id.sampleCount = 1;
    id.pixelFormat = gpu::PixelFormat::Rgba16F;
    id.usage.storageImage = true;
    id.label = "ocean fft tile";
    image_ = device.make_image(id);
    vd = gpu::ViewDesc{};
    vd.storageImage.image = image_;
    vd.label = "ocean fft tile storage view";
    storageView_ = image_.id ? device.make_view(vd) : gpu::View{};
    vd = gpu::ViewDesc{};
    vd.texture.image = image_;
    vd.label = "ocean fft tile texture view";
    view_ = image_.id ? device.make_view(vd) : gpu::View{};
    const auto valid = [&](auto h) { return h.id && device.state(h) == gpu::ResourceState::Valid; };
    if (!valid(buffer_) || !valid(bufferView_) || !valid(image_) || !valid(storageView_) || !valid(view_)) {
        free_tile(gpu);
        why_ = "the graphics driver could not make the FFT buffer or image (see the sokol log lines above)";
        return false;
    }
    n_ = n;
    return true;
}

bool OceanFft::available(Gpu& gpu) {
    if (disabled_) return false;
    if (support_ != 0) return support_ > 0;
    gpu::Device& device = gpu.device();
    bool ok = false;
    std::string why;
    const gpu::Backend backend = device.backend();
    if (backend == gpu::Backend::D3d12 || backend == gpu::Backend::Vulkan) {
        // The feature table has no column of their own for these (feature_backend_of): the device answers itself.
        ok = device.features().compute;
        if (!ok) why = "this device has no compute shaders";
    } else {
        const FeatureEnv env = feature_env_from_device(device);
        ok = feature_supported(env, find_feature("computeShaders"), &why);
    }
    if (ok) {
        const gpu::PixelFormatCaps caps = device.pixel_format_caps(gpu::PixelFormat::Rgba16F);
        if (!caps.write || !caps.sample) {
            ok = false;
            why = "this graphics backend cannot write a 16-bit float image from a compute shader";
        }
    }
    support_ = ok ? 1 : -1;
    if (!ok) {
        why_ = why;
        FA_INFO("render", "The ocean is drawn without the FFT detail: {}.", why_);
    }
    return ok;
}

bool OceanFft::prepare(Gpu& gpu, int n) {
    if (n < kOceanFftSizeLow || n > kOceanFftSizeHigh || (n & (n - 1)) != 0 || !available(gpu)) return false;
    if (!rows_.id && !make_shaders(gpu)) {
        support_ = -1;
        FA_WARN("render", "The ocean is drawn without the FFT detail: {}.", why_);
        return false;
    }
    // The two compute pipelines are made here, outside any pass, and not when the passes are recorded: a driver that refuses one is known before
    // the frame plans a tile and fills the ocean rows (the caller clears them when this answers false).
    if (gpu.device().state(gpu.compute_pipeline(rows_)) != gpu::ResourceState::Valid ||
        gpu.device().state(gpu.compute_pipeline(cols_)) != gpu::ResourceState::Valid) {
        support_ = -1;
        why_ = "the FFT pipelines were refused by this graphics driver (see the log lines above)";
        free_tile(gpu);
        FA_WARN("render", "The ocean is drawn without the FFT detail: {}.", why_);
        return false;
    }
    if (n_ != n && !make_tile(gpu, n)) {
        support_ = -1;
        FA_WARN("render", "The ocean is drawn without the FFT detail: {}.", why_);
        return false;
    }
    idleFrames_ = 0;
    return true;
}

void OceanFft::end_frame(Gpu& gpu, bool asked, bool wanted) {
    if (asked) {
        idleFrames_ = 0;
        return;
    }
    if (n_ <= 0) return;
    if (!wanted || ++idleFrames_ >= kIdleFrames) {
        free_tile(gpu);
        idleFrames_ = 0;
    }
}

void OceanFft::record(Gpu& gpu, gpu::CommandList& list, const OceanFftSpectrum& s, double seconds, float scale) {
    if (support_ <= 0 || n_ <= 0 || !rows_.id || !s.valid) return;
    gpu::Device& device = gpu.device();
    // prepare() made both pipelines (cached by the Gpu); one the cache dropped since is made again, and one that fails now skips the frame (the
    // tile keeps its last picture) and is not tried every frame: the Gpu remembers a refused program.
    const gpu::Pipeline rowsPip = gpu.compute_pipeline(rows_);
    const gpu::Pipeline colsPip = gpu.compute_pipeline(cols_);
    if (device.state(rowsPip) != gpu::ResourceState::Valid || device.state(colsPip) != gpu::ResourceState::Valid)
        return;
    const float a[4] = {float(n_), float(ocean_fft_tile_metres(n_)),
                        float(std::fmod(seconds, kWaterTimePeriod) / kWaterTimePeriod), scale};
    const float sp[4] = {float(s.alpha), float(s.peak), float(s.gamma), float(s.windRad)};
    {
        ocean_fft_offt_row_params_t u{};
        std::copy(a, a + 4, u.offt_a);
        std::copy(sp, sp + 4, u.offt_s);
        gpu::Bindings bind{};
        bind.views[VIEW_ocean_fft_offt_mid_buf] = bufferView_;
        list.begin_compute_pass("ocean-fft-rows");
        list.set_pipeline(rowsPip);
        list.set_bindings(bind);
        list.set_uniforms(UB_ocean_fft_offt_row_params, gpu::Range{&u, sizeof(u)});
        list.dispatch(n_, 1, 1);
        list.end_pass();
    }
    {
        ocean_fft_offt_col_params_t u{};
        std::copy(a, a + 4, u.offt_a);
        std::copy(sp, sp + 4, u.offt_s);
        gpu::Bindings bind{};
        bind.views[VIEW_ocean_fft_offt_mid_in_buf] = bufferView_;
        bind.views[VIEW_ocean_fft_offt_img] = storageView_;
        list.begin_compute_pass("ocean-fft-cols");
        list.set_pipeline(colsPip);
        list.set_bindings(bind);
        list.set_uniforms(UB_ocean_fft_offt_col_params, gpu::Range{&u, sizeof(u)});
        list.dispatch(n_, 1, 1);
        list.end_pass();
    }
    gpu.note_work();
    ++runs_;
}

void OceanFft::release(Gpu& gpu) {
    free_tile(gpu);
    if (rows_.id) gpu.destroy_shader(rows_);
    if (cols_.id) gpu.destroy_shader(cols_);
    rows_ = cols_ = {};
    if (support_ > 0) support_ = 0;
}

}  // namespace fa::render
