// The shading rate image of the eyes' passes (Features::shadingRateImage: Vulkan and D3D12). Only the passes that shade
// the eyes' scene take it; shadows, the depth and normal prepass, the effects that read neighbouring pixels (ambient
// occlusion, reflections, the post stack), the screen-space panel and the copies to the eyes' images are at every pixel.
// The full-screen draws inside a scene pass (the path tracer's picture, the ambient occlusion applied over the opaque
// meshes, the camera's fog) turn the rate off for themselves (CommandList::set_full_rate).
#include "renderer_impl.h"

#include "foveation.h"

#include <algorithm>
#include <cmath>

namespace fa {

void Renderer::Impl::free_rate_images() {
    for (RateImage& r : rateImages) {
        if (r.view.id) gpu.device().destroy_view(r.view);
        if (r.image.id) gpu.device().destroy_image(r.image);
        r = {};
    }
}

gpu::View Renderer::Impl::foveation_view(gpu::CommandList& cl, int eye, bool shared, int width, int height) {
    const gpu::Features& features = gpu.device().features();
    if (!stereoView || eye < 0 || eye > 1 || stereoView->foveation <= 0 || !features.shadingRateImage) return {};
    const gpu::Limits& limits = gpu.device().limits();
    const int tile = limits.shadingRateTile;
    if (tile <= 0 || width <= 0 || height <= 0) return {};
    const int across = (width + tile - 1) / tile, down = (height + tile - 1) / tile;
    RateImage& r = rateImages[std::size_t(shared ? 2 : eye)];
    if (!r.image.id || r.w != across || r.h != down) {
        if (r.view.id) gpu.device().destroy_view(r.view);
        if (r.image.id) gpu.device().destroy_image(r.image);
        r = {};
        gpu::ImageDesc d;
        d.usage.shadingRate = true;
        d.usage.writeTransient = true;
        d.width = across;
        d.height = down;
        d.pixelFormat = gpu::PixelFormat::R8Ui;
        d.label = "foveation-rates";
        r.image = gpu.device().make_image(d);
        gpu::ViewDesc vd;
        vd.texture.image = r.image;
        vd.label = "foveation-rates";
        r.view = gpu.device().make_view(vd);
        if (gpu.device().state(r.view) != gpu::ResourceState::Valid) {
            gpu.device().destroy_view(r.view);
            gpu.device().destroy_image(r.image);
            r = {};
            return {};
        }
        r.w = across;
        r.h = down;
    }
    // Where each eye looks, to the nearest tile, so that a gaze that barely moves writes nothing.
    std::array<Vec2, 2> centres{};
    const int count = shared ? 2 : 1;
    const float eyeWidth = shared ? 0.5f * float(width) : float(width);
    std::uint64_t key = std::uint64_t(std::min(stereoView->foveation, 3));
    for (int i = 0; i < count; ++i) {
        const Vec2 c = render::foveation_centre(stereoView->eyes[std::size_t(shared ? i : eye)], stereoView->gaze);
        const float tx = std::round(c.x * eyeWidth / float(tile)), ty = std::round(c.y * float(height) / float(tile));
        centres[std::size_t(i)] = Vec2{float(i) * eyeWidth + tx * float(tile), ty * float(tile)};
        key = key * 100003u + std::uint64_t(int(tx));
        key = key * 100003u + std::uint64_t(int(ty));
    }
    key = key * 100003u + std::uint64_t(width);
    key = key * 100003u + std::uint64_t(height) + 1;  // never 0, the key of an image not written yet
    if (r.key != key) {
        std::vector<std::uint8_t> rates;
        render::foveation_rates(stereoView->foveation, width, height, tile, limits.shadingRateMaxSide,
                                std::span<const Vec2>(centres.data(), std::size_t(count)), rates);
        gpu::ImageWrite w;
        w.data = {rates.data(), rates.size()};
        w.bytesPerRow = across;
        w.dst.image = r.image;
        w.size = {across, down, 1};
        cl.write_image(w);
        r.key = key;
    }
    return r.view;
}

}  // namespace fa
