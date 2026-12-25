#include "xr_images.h"

#include <string>

#include "fa/platform/openxr_graphics.h"

namespace fa::render {
namespace {

    // The numbers of a swapchain's images, out of the structure of the API.
template <class Structure, class Read>
Result<std::vector<std::uint64_t>> image_handles(const xr::Swapchain& chain, u32 count,
                                                            openxr::XrStructureType type, Read read) {
        Structure blank{};
        blank.type = type;
        std::vector<Structure> images(count, blank);
        if (Result<void> r = chain.images(reinterpret_cast<openxr::XrSwapchainImageBaseHeader*>(images.data()), count);
            !r)
            return r.error();
        std::vector<std::uint64_t> out;
        for (const Structure& image : images) out.push_back(read(image));
        return out;
    }

    Result<std::vector<std::uint64_t>> handles_of(XrApi api, const xr::Swapchain& chain, u32 count) {
        const auto pointer = [](const auto& image) {
            return static_cast<std::uint64_t>(reinterpret_cast<std::uintptr_t>(image.texture));
        };
        const auto number = [](const auto& image) { return static_cast<std::uint64_t>(image.image); };
        switch (api) {
            case XrApi::D3d11:
                return image_handles<openxr::XrSwapchainImageD3D11KHR>(
                    chain, count, openxr::XR_TYPE_SWAPCHAIN_IMAGE_D3D11_KHR, pointer);
            case XrApi::D3d12:
                return image_handles<openxr::XrSwapchainImageD3D12KHR>(
                    chain, count, openxr::XR_TYPE_SWAPCHAIN_IMAGE_D3D12_KHR, pointer);
            case XrApi::Vulkan:
                return image_handles<openxr::XrSwapchainImageVulkanKHR>(
                    chain, count, openxr::XR_TYPE_SWAPCHAIN_IMAGE_VULKAN_KHR, number);
            case XrApi::OpenGL:
            case XrApi::OpenGLES: break;
        }
        if (api == XrApi::OpenGLES)
            return image_handles<openxr::XrSwapchainImageOpenGLESKHR>(
                chain, count, openxr::XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_ES_KHR, number);
        return image_handles<openxr::XrSwapchainImageOpenGLKHR>(chain, count,
                                                                openxr::XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_KHR, number);
    }

}  // namespace

Result<void> make_xr_images(XrApi api, xr::Runtime& runtime, openxr::XrSession session, gpu::Device& device,
                            const XrImageDesc& desc, XrImages& out) {
    openxr::XrSwapchainCreateInfo info{};
    info.type = openxr::XR_TYPE_SWAPCHAIN_CREATE_INFO;
    info.usageFlags = desc.usage;
    info.format = desc.format;
    info.sampleCount = info.faceCount = info.arraySize = info.mipCount = 1;
    info.width = static_cast<std::uint32_t>(desc.width);
    info.height = static_cast<std::uint32_t>(desc.height);
    Result<xr::Swapchain> made = xr::Swapchain::create(runtime, session, info);
    if (!made) return made.error();
    out.chain = std::move(made).value();
    const Result<u32> count = out.chain.image_count();
    if (!count) return count.error();
    if (*count == 0 || *count > 16)
        return Error{"The headset's runtime made a swapchain without images",
                     "restart the headset's software and try again"};
    const Result<std::vector<std::uint64_t>> handles = handles_of(api, out.chain, *count);
    if (!handles) return handles.error();
    // The runtime's calls may use the OpenGL context that sokol keeps a cache of.
    const gpu::Backend backend = device.info().backend;
    if (backend == gpu::Backend::Gl || backend == gpu::Backend::Gles3) device.reset_state_cache();
    for (const std::uint64_t handle : *handles) {
        gpu::ImageImport import;
        import.handle = handle;
        import.width = desc.width;
        import.height = desc.height;
        import.format = desc.pixel;
        import.label = "headset image";
        const gpu::Image image = device.import_image(import);
        out.images.push_back(image);
        gpu::ViewDesc view;
        if (gpu::pixel_format_depth(desc.pixel))
            view.depthStencilAttachment.image = image;
        else
            view.colorAttachment.image = image;
        view.label = "headset image";
        const bool imported = device.state(image) == gpu::ResourceState::Valid;
        out.views.push_back(imported ? device.make_view(view) : gpu::View{});
        if (!imported || device.state(out.views.back()) != gpu::ResourceState::Valid)
            return Error{"The graphics device cannot draw into the headset's images (" +
                             std::string(gpu::pixel_format_name(desc.pixel)) + ")",
                         "see the gpu lines of the log"};
    }
    return {};
}

void destroy_xr_images(gpu::Device* device, XrImages& images) {
    if (device) {
        for (const gpu::View view : images.views) device->destroy_view(view);
        for (const gpu::Image image : images.images) device->destroy_image(image);
    }
    images.views.clear();
    images.images.clear();
    images.chain.destroy();
}

}  // namespace fa::render
