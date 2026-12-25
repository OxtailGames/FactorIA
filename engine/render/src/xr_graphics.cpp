// fa/render/xr_graphics.h: the headset's graphics requirements, the GPU the device has to be made on, the swapchains and
// the copy of the two eyes into them (docs/design/XR.md, "Images").
#include "fa/render/xr_graphics.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/platform/openxr_graphics.h"
#include "fa/platform/xr_gl.h"
#include "fa/platform/xr_swapchain.h"
#include "gpu/device.h"
#include "render_internal.h"
#include "xr_images.h"
#include "xr_layers.h"

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <dxgi.h>
#include <windows.h>
#endif

namespace fa::render {
namespace {

// An sRGB colour format a runtime may offer, in its API's own number.
struct Format {
    std::int64_t value = 0;
    gpu::PixelFormat pixel = gpu::PixelFormat::None;
};

// DXGI_FORMAT_R8G8B8A8_UNORM_SRGB (29), DXGI_FORMAT_B8G8R8A8_UNORM_SRGB (91), VK_FORMAT_R8G8B8A8_SRGB (43),
// VK_FORMAT_B8G8R8A8_SRGB (50), GL_SRGB8_ALPHA8 (0x8C43). The sokol backends have no BGRA sRGB format.
constexpr Format kD3d11Formats[] = {{29, gpu::PixelFormat::Srgb8A8}};
constexpr Format kD3d12Formats[] = {{29, gpu::PixelFormat::Srgb8A8}, {91, gpu::PixelFormat::Sbgr8A8}};
constexpr Format kVulkanFormats[] = {{43, gpu::PixelFormat::Srgb8A8}, {50, gpu::PixelFormat::Sbgr8A8}};
constexpr Format kGlFormats[] = {{0x8C43, gpu::PixelFormat::Srgb8A8}};

// DXGI_FORMAT_D32_FLOAT, VK_FORMAT_D32_SFLOAT, GL_DEPTH_COMPONENT32F: the depth image the engine writes.
constexpr std::int64_t depth_format_of(XrApi api) {
    switch (api) {
        case XrApi::D3d11:
        case XrApi::D3d12: return 40;
        case XrApi::Vulkan: return 126;
        case XrApi::OpenGL:
        case XrApi::OpenGLES: break;
    }
    return 0x8CAC;
}

std::span<const Format> formats_of(XrApi api) {
    switch (api) {
        case XrApi::D3d11: return kD3d11Formats;
        case XrApi::D3d12: return kD3d12Formats;
        case XrApi::Vulkan: return kVulkanFormats;
        case XrApi::OpenGL:
        case XrApi::OpenGLES: break;
    }
    return kGlFormats;
}

const char* api_name(XrApi api) {
    switch (api) {
        case XrApi::D3d11: return "d3d11";
        case XrApi::D3d12: return "d3d12";
        case XrApi::Vulkan: return "vulkan";
        case XrApi::OpenGLES: return "opengles";
        case XrApi::OpenGL: break;
    }
    return "opengl";
}

constexpr bool is_gl_api(XrApi api) { return api == XrApi::OpenGL || api == XrApi::OpenGLES; }

constexpr const char* kAdapterHint =
    "set \"xr\": {\"start\": \"auto\"} in factoria.json so that the graphics device is made on the headset's GPU, or "
    "plug the headset into the GPU the game draws with and restart";

std::string luid_text(XrLuid luid) {
    char text[32];
    std::snprintf(text, sizeof(text), "adapter %08x:%08x", static_cast<unsigned>(luid.second),
                  static_cast<unsigned>(luid.first));
    return text;
}

// The name DXGI gives the card of a LUID; "" elsewhere or when there is none.
std::string dxgi_adapter_name(XrLuid luid) {
    std::string out;
#if defined(_WIN32)
    IDXGIFactory1* factory = nullptr;
    if (FAILED(CreateDXGIFactory1(__uuidof(IDXGIFactory1), reinterpret_cast<void**>(&factory)))) return out;
    IDXGIAdapter1* adapter = nullptr;
    for (UINT i = 0; out.empty() && factory->EnumAdapters1(i, &adapter) == S_OK; ++i) {
        DXGI_ADAPTER_DESC1 desc{};
        if (SUCCEEDED(adapter->GetDesc1(&desc)) && desc.AdapterLuid.LowPart == luid.first &&
            desc.AdapterLuid.HighPart == luid.second) {
            char name[400] = {};
            WideCharToMultiByte(CP_UTF8, 0, desc.Description, -1, name, static_cast<int>(sizeof(name)) - 1, nullptr,
                                nullptr);
            out = name;
        }
        adapter->Release();
    }
    factory->Release();
#else
    (void)luid;
#endif
    return out;
}

// VkPhysicalDeviceProperties::deviceName through the device's loader; "" when it cannot be asked.
std::string vulkan_device_name(const gpu::NativeDevice& native, const void* physical) {
    if (!native.getInstanceProcAddr || !native.instance || !physical) return {};
    using Function = void (*)();
    using GetProc = Function(FA_XRAPI_PTR*)(const void* instance, const char* name);
    using GetProperties = void(FA_XRAPI_PTR*)(const void* physicalDevice, void* properties);
    const auto lookup = reinterpret_cast<GetProc>(native.getInstanceProcAddr);
    const auto get = reinterpret_cast<GetProperties>(lookup(native.instance, "vkGetPhysicalDeviceProperties"));
    if (!get) return {};
    // Five uint32 (20 bytes), then deviceName[256]; the whole structure is under 1 KiB.
    alignas(8) std::array<char, 2048> properties{};
    get(physical, properties.data());
    const char* first = properties.data() + 20;
    return std::string(first, std::find(first, first + 256, '\0'));
}

// Extensions that are part of the core of the device's Vulkan version: there without being enabled.
bool in_vulkan_core(const std::string& name, std::uint32_t apiVersion) {
    const std::uint32_t minor = (apiVersion >> 12) & 0x3ffu;
    static constexpr const char* kIn11[] = {"VK_KHR_external_memory_capabilities",
                                            "VK_KHR_external_memory",
                                            "VK_KHR_external_semaphore_capabilities",
                                            "VK_KHR_external_semaphore",
                                            "VK_KHR_external_fence_capabilities",
                                            "VK_KHR_external_fence",
                                            "VK_KHR_get_physical_device_properties2",
                                            "VK_KHR_get_memory_requirements2",
                                            "VK_KHR_dedicated_allocation",
                                            "VK_KHR_maintenance1",
                                            "VK_KHR_maintenance2",
                                            "VK_KHR_maintenance3",
                                            "VK_KHR_bind_memory2",
                                            "VK_KHR_multiview"};
    static constexpr const char* kIn12[] = {"VK_KHR_create_renderpass2", "VK_KHR_timeline_semaphore",
                                            "VK_KHR_image_format_list"};
    const auto has = [&](const auto& list) {
        return std::any_of(std::begin(list), std::end(list), [&](const char* one) { return name == one; });
    };
    return (minor >= 1 && has(kIn11)) || (minor >= 2 && has(kIn12));
}

class Graphics final : public XrGraphics {
public:
    explicit Graphics(XrApi api) : api_(api) {}

    std::string_view extension() const override {
        switch (api_) {
            case XrApi::D3d11: return openxr::XR_KHR_D3D11_ENABLE_EXTENSION_NAME;
            case XrApi::D3d12: return openxr::XR_KHR_D3D12_ENABLE_EXTENSION_NAME;
            case XrApi::Vulkan: return openxr::XR_KHR_VULKAN_ENABLE2_EXTENSION_NAME;
            case XrApi::OpenGL:
            case XrApi::OpenGLES: break;
        }
        return api_ == XrApi::OpenGLES ? openxr::XR_KHR_OPENGL_ES_ENABLE_EXTENSION_NAME
                                       : openxr::XR_KHR_OPENGL_ENABLE_EXTENSION_NAME;
    }
    std::string_view fallback_extension() const override {
        if (api_ == XrApi::Vulkan) return openxr::XR_KHR_VULKAN_ENABLE_EXTENSION_NAME;
        return {};
    }
    std::vector<const char*> optional_extensions() const override {
        return {openxr::XR_KHR_COMPOSITION_LAYER_CYLINDER_EXTENSION_NAME,
                openxr::XR_KHR_COMPOSITION_LAYER_DEPTH_EXTENSION_NAME};
    }
    std::string panel_block() const override { return stopped_.empty() ? quads_.refused() : stopped_; }
    std::string depth_block() const override {
        if (!stopped_.empty()) return stopped_;
        if (!runtime_ || !runtime_->has(openxr::XR_KHR_COMPOSITION_LAYER_DEPTH_EXTENSION_NAME))
            return "the headset's runtime has no XR_KHR_composition_layer_depth";
        if (depthFormat_ == 0) return "the headset's runtime offers no 32-bit float depth image";
        return depthRefused_;
    }
    bool depth_sent() const override { return depthSent_ && submitted_ != 0 && failures_ == 0; }

    std::unique_lock<std::mutex> queue_lock() override {
        gpu::Device* dev = api_ == XrApi::Vulkan ? device() : nullptr;
        return dev ? dev->lock_queue() : std::unique_lock<std::mutex>{};
    }

    void describe(xr::Info& info) const override {
        if (format_.value == 0 || width_ == 0) return;
        info.graphicsApi = api_name(api_);
        info.gpu = gpuName_;
        info.imageFormat = gpu::pixel_format_name(format_.pixel);
        info.imageWidth = static_cast<u32>(width_);
        info.imageHeight = static_cast<u32>(height_);
        info.imageCount = static_cast<u32>(eyes_[0].images.size());
    }

    std::optional<XrLuid> adapter_luid() const override { return luid_; }

    void set_first_size_scale(double scale) override { firstScale_ = scale; }

    void attach(Renderer* renderer) override {
        if (renderer_ && renderer_ != renderer) {
            quads_.destroy(device());
            destroy_images();
            stale_ = true;
        }
        renderer_ = renderer;
    }

    bool is_gl_device(const gpu::Device& dev) const {
        return dev.info().backend == (api_ == XrApi::OpenGLES ? gpu::Backend::Gles3 : gpu::Backend::Gl);
    }

    void restore_state() override {
        gpu::Device* dev = device();
        if (dev && is_gl_device(*dev)) dev->reset_state_cache();
    }

    Result<void> requirements(xr::Runtime& runtime, openxr::XrSystemId system) override {
        runtime_ = &runtime;
        system_ = system;
        switch (api_) {
            case XrApi::D3d11:
                return d3d_requirements("xrGetD3D11GraphicsRequirementsKHR",
                                        openxr::XR_TYPE_GRAPHICS_REQUIREMENTS_D3D11_KHR);
            case XrApi::D3d12:
                return d3d_requirements("xrGetD3D12GraphicsRequirementsKHR",
                                        openxr::XR_TYPE_GRAPHICS_REQUIREMENTS_D3D12_KHR);
            case XrApi::Vulkan: return vulkan_requirements();
            case XrApi::OpenGL:
            case XrApi::OpenGLES: break;
        }
        return gl_requirements();
    }

    std::shared_ptr<const gpu::AdapterRequest> adapter_request() override {
        if (!runtime_ || is_gl_api(api_)) return nullptr;
        auto out = std::make_shared<gpu::AdapterRequest>();
        if (api_ != XrApi::Vulkan) {
            if (!luid_) return nullptr;
            out->luidSet = true;
            out->luidLow = luid_->first;
            out->luidHigh = luid_->second;
            return out;
        }
        out->physicalDevice = [this](void* instance) { return physical_device(instance); };
        if (!enable2_) {
            out->instanceExtensions = vulkan_extensions("xrGetVulkanInstanceExtensionsKHR");
            out->deviceExtensions = vulkan_extensions("xrGetVulkanDeviceExtensionsKHR");
            return out;
        }
        out->createInstance = [this](void* gipa, const void* createInfo, void** instance) {
            const auto create =
                reinterpret_cast<openxr::PFN_xrCreateVulkanInstanceKHR>(runtime_->lookup("xrCreateVulkanInstanceKHR"));
            openxr::XrVulkanInstanceCreateInfoKHR info{};
            info.type = openxr::XR_TYPE_VULKAN_INSTANCE_CREATE_INFO_KHR;
            info.systemId = system_;
            info.pfnGetInstanceProcAddr = reinterpret_cast<openxr::PFN_fa_vkVoidFunction>(gipa);
            info.vulkanCreateInfo = createInfo;
            std::int32_t vk = 0;
            if (!create || !openxr::succeeded(create(runtime_->instance, &info, instance, &vk)))
                return -3;  // VK_ERROR_INITIALIZATION_FAILED
            return static_cast<int>(vk);
        };
        out->createDevice = [this](void* gipa, void* physical, const void* createInfo, void** made) {
            const auto create =
                reinterpret_cast<openxr::PFN_xrCreateVulkanDeviceKHR>(runtime_->lookup("xrCreateVulkanDeviceKHR"));
            openxr::XrVulkanDeviceCreateInfoKHR info{};
            info.type = openxr::XR_TYPE_VULKAN_DEVICE_CREATE_INFO_KHR;
            info.systemId = system_;
            info.pfnGetInstanceProcAddr = reinterpret_cast<openxr::PFN_fa_vkVoidFunction>(gipa);
            info.vulkanPhysicalDevice = physical;
            info.vulkanCreateInfo = createInfo;
            std::int32_t vk = 0;
            if (!create || !openxr::succeeded(create(runtime_->instance, &info, made, &vk)))
                return -3;  // VK_ERROR_INITIALIZATION_FAILED
            if (vk == 0) madeByRuntime_ = true;
            return static_cast<int>(vk);
        };
        return out;
    }

    const void* session_binding() override {
        gpu::Device* dev = device();
        if (!dev) return nullptr;
        const gpu::NativeDevice native = dev->native();
        void* nativeDevice = const_cast<void*>(native.device);
        switch (api_) {
            case XrApi::D3d11:
                d3d11_ = {openxr::XR_TYPE_GRAPHICS_BINDING_D3D11_KHR, nullptr, nativeDevice};
                return &d3d11_;
            case XrApi::D3d12:
                d3d12_ = {openxr::XR_TYPE_GRAPHICS_BINDING_D3D12_KHR, nullptr, nativeDevice,
                          const_cast<void*>(native.context)};
                return &d3d12_;
            case XrApi::Vulkan:
                vulkan_ = {openxr::XR_TYPE_GRAPHICS_BINDING_VULKAN_KHR,
                           nullptr,
                           const_cast<void*>(native.instance),
                           const_cast<void*>(native.physicalDevice),
                           nativeDevice,
                           native.graphicsFamily,
                           native.graphicsQueueIndex};
                return &vulkan_;
            case XrApi::OpenGL:
            case XrApi::OpenGLES: break;
        }
        return glBinding_;
    }

    Result<void> session_created(xr::Runtime& runtime, openxr::XrSession session,
                                 std::span<const openxr::XrViewConfigurationView> views) override {
        runtime_ = &runtime;
        session_ = session;
        gpu::Device* dev = device();
        if (!dev)
            return Error{"There is no graphics device to draw the headset's images with",
                         "start XR in a game that has a window and a renderer"};
        if (views.size() < 2) return Error{"The headset does not have two views", "stereo headsets only"};
        std::uint32_t count = 0;
        openxr::XrResult r = runtime.api.xrEnumerateSwapchainFormats(session, 0, &count, nullptr);
        if (!openxr::succeeded(r)) return runtime.failure("xrEnumerateSwapchainFormats", r);
        std::vector<std::int64_t> offered(count);
        if (count != 0) {
            r = runtime.api.xrEnumerateSwapchainFormats(session, count, &count, offered.data());
            if (!openxr::succeeded(r)) return runtime.failure("xrEnumerateSwapchainFormats", r);
            offered.resize(std::min<std::size_t>(count, offered.size()));
        }
        format_ = {};
        const std::span<const Format> wanted = formats_of(api_);
        for (const std::int64_t value : offered) {  // the runtime's order is its preference
            const auto it =
                std::find_if(wanted.begin(), wanted.end(), [value](const Format& f) { return f.value == value; });
            if (it == wanted.end()) continue;
            format_ = *it;
            break;
        }
        if (format_.value == 0) return no_format(offered);
        const std::int64_t depth = depth_format_of(api_);
        depthFormat_ = std::find(offered.begin(), offered.end(), depth) != offered.end() ? depth : 0;
        depthRefused_.clear();

        const auto side = [](std::uint32_t px) { return static_cast<int>(std::clamp<std::uint32_t>(px, 1u, 16384u)); };
        maxWidth_ = side(std::min(views[0].maxImageRectWidth, views[1].maxImageRectWidth));
        maxHeight_ = side(std::min(views[0].maxImageRectHeight, views[1].maxImageRectHeight));
        gpuName_ = device_name();
        submitted_ = 0;
        failures_ = 0;
        stale_ = false;
        // Rounded as XrPlay::eye_size rounds the size the eyes are drawn at.
        const auto first = [this, &side](std::uint32_t px, int most) {
            const double scaled = std::round(static_cast<double>(std::min(px, 8192u)) * firstScale_);
            return std::min(side(static_cast<std::uint32_t>(std::clamp(scaled, 1.0, 8192.0))), most);
        };
        return make_swapchains(first(views[0].recommendedImageRectWidth, maxWidth_),
                               first(views[0].recommendedImageRectHeight, maxHeight_));
    }

    void layers(const xr::FrameLayers& frame, std::vector<const openxr::XrCompositionLayerBaseHeader*>& out) override {
        gpu::Device* dev = device();
        if (!dev || format_.value == 0 || failures_ >= kFailureLimit || frame.views.size() < 2) return;
        const RendererDeviceAccess::EyePictures pictures = RendererDeviceAccess::eye_pictures(*renderer_);
        if (pictures.serial == 0) return;
        if (pictures.serial == submitted_ && !stale_) {
            // No new picture: the runtime shows the images released last, where they were drawn from.
            push_layers(frame, out);
            return;
        }
        restore_state();
        const int width = std::min(pictures.width, maxWidth_);
        const int height = std::min(pictures.height, maxHeight_);
        if (stale_ || width != width_ || height != height_) {
            if (Result<void> r = make_swapchains(width, height); !r) {
                failures_ = kFailureLimit;
                stop(r.error().to_string());
                return;
            }
            stale_ = false;
        }
        std::array<u32, 2> index{};
        for (std::size_t i = 0; i < eyes_.size(); ++i) {
            const Result<u32> acquired = eyes_[i].chain.acquire(queue_lock());
            if (!acquired || *acquired >= eyes_[i].views.size()) {
                for (std::size_t k = 0; k < i; ++k) release(eyes_[k]);
                failed(acquired ? "the runtime gave an image it does not have" : acquired.error().to_string());
                return;
            }
            index[i] = *acquired;
        }
        quads_.acquire(api_, *runtime_, session_, *dev, format_.value, format_.pixel, pictures.quads,
                       [this] { return queue_lock(); });
        std::array<u32, 2> depthIndex{};
        const bool depth = pictures.depth && depth_block().empty() && acquire_depth(*dev, depthIndex);
        restore_state();  // after the acquires and waits, right before the renderer draws again
        for (std::size_t i = 0; i < eyes_.size(); ++i)
            RendererDeviceAccess::copy_eye(*renderer_, static_cast<int>(i), eyes_[i].images[index[i]],
                                           eyes_[i].views[index[i]], format_.pixel, width_, height_);
        quads_.copy(*renderer_, format_.pixel, pictures.quads);
        if (depth)
            for (std::size_t i = 0; i < depth_.size(); ++i)
                RendererDeviceAccess::copy_depth(*renderer_, static_cast<int>(i), depth_[i].images[depthIndex[i]],
                                                 depth_[i].views[depthIndex[i]], width_, height_);
        RendererDeviceAccess::commit(*renderer_);
        quads_.release([this] { return queue_lock(); });
        depthSent_ = depth;
        if (depth) {
            bool back = true;
            for (XrImages& one : depth_) back = release(one) && back;
            if (!back) {
                depthSent_ = false;
                refuse_depth("xrReleaseSwapchainImage failed for a depth image");
            }
        }
        bool released = true;
        for (XrImages& eye : eyes_) released = release(eye) && released;
        if (!released) {
            failed("xrReleaseSwapchainImage failed");
            return;
        }
        failures_ = 0;
        submitted_ = pictures.serial;
        for (std::size_t i = 0; i < eyes_.size(); ++i) {
            openxr::XrCompositionLayerProjectionView& view = projectionViews_[i];
            view = {};
            view.type = openxr::XR_TYPE_COMPOSITION_LAYER_PROJECTION_VIEW;
            view.pose = frame.views[i].pose;
            view.fov = frame.views[i].fov;
            view.subImage.swapchain = eyes_[i].chain.handle();
            view.subImage.imageRect.extent = {width_, height_};
            if (!depthSent_) continue;
            // Window depth as the engine writes it: 0 on the near plane, 1 on the far one, not reversed.
            openxr::XrCompositionLayerDepthInfoKHR& info = depthInfos_[i];
            info = {};
            info.type = openxr::XR_TYPE_COMPOSITION_LAYER_DEPTH_INFO_KHR;
            info.subImage.swapchain = depth_[i].chain.handle();
            info.subImage.imageRect.extent = {width_, height_};
            info.minDepth = 0.0f;
            info.maxDepth = 1.0f;
            info.nearZ = pictures.nearZ;
            info.farZ = pictures.farZ;
            view.next = &info;
        }
        push_layers(frame, out);
    }

    bool reads_depth() const override { return is_gl_api(api_) || api_ == XrApi::Vulkan; }

    std::vector<real_depth::NativeImage> depth_images(const EnumerateImages& enumerate, int width,
                                                      int height) override {
        depth_closing();
        gpu::Device* dev = device();
        if (!dev || !reads_depth()) return {};
        const Result<std::vector<std::uint64_t>> handles = depth_handles(enumerate);
        restore_state();  // the runtime's calls may use the OpenGL context that sokol keeps a cache of
        if (!handles) {
            log(LogLevel::Warn, "xr", handles.error().to_string());
            return {};
        }
        std::vector<real_depth::NativeImage> out;
        for (const std::uint64_t handle : *handles) {
            gpu::ImageImport import;
            import.handle = handle;
            import.width = width;
            import.height = height;
            import.layers = 2;
            import.format = gpu::PixelFormat::Depth;
            if (api_ == XrApi::Vulkan) import.nativeFormat = 124;  // VK_FORMAT_D16_UNORM, what the runtime makes
            import.label = "headset depth";
            const gpu::Image image = dev->import_image(import);
            depthImages_.push_back(image);
            real_depth::NativeImage made;
            made.bottomRow = api_ != XrApi::Vulkan;
            const auto view = [&](const gpu::ViewDesc& desc) {
                const gpu::View v = dev->make_view(desc);
                depthViews_.push_back(v);
                return dev->state(v) == gpu::ResourceState::Valid ? v.id : 0u;
            };
            bool ok = dev->state(image) == gpu::ResourceState::Valid;
            if (ok) {
                gpu::ViewDesc sample;
                sample.texture.image = image;
                sample.label = "headset depth";
                made.sample = view(sample);
                ok = made.sample != 0;
            }
            if (!ok) {
                log(LogLevel::Warn, "xr",
                    "the graphics device cannot read the headset's depth images: the room's surfaces hide instead");
                depth_closing();
                return {};
            }
            out.push_back(made);
        }
        return out;
    }

    void depth_closing() override {
        gpu::Device* dev = device();
        if (dev && !depthImages_.empty()) {
            if (Result<void> r = dev->wait_idle(); !r) log(LogLevel::Warn, "xr", r.error().to_string());
            for (const gpu::View view : depthViews_) dev->destroy_view(view);
            for (const gpu::Image image : depthImages_) dev->destroy_image(image);
        }
        depthViews_.clear();
        depthImages_.clear();
    }

    void session_ending(xr::Runtime&) override {
        depth_closing();
        quads_.destroy(device());
        destroy_images();
        runtime_ = nullptr;
        session_ = {};
        format_ = {};
        submitted_ = 0;
        failures_ = 0;
        stopped_.clear();
        stale_ = false;
        depthFormat_ = 0;
        depthRefused_.clear();
    }

private:
    static constexpr int kFailureLimit = 3;  // frames in a row without images before it gives up

    gpu::Device* device() const { return renderer_ ? RendererDeviceAccess::device(*renderer_) : nullptr; }

    template <class Function>
    Function function(const char* name) const {
        return reinterpret_cast<Function>(runtime_->lookup(name));
    }

    Error missing(const char* name) const {
        return Error{"The OpenXR runtime " + runtime_->name + " has no " + name,
                     "update the headset's software, or choose another active OpenXR runtime"};
    }

    Result<void> d3d_requirements(const char* name, openxr::XrStructureType type) {
        const auto ask = function<openxr::PFN_xrGetGraphicsRequirementsKHR>(name);
        if (!ask) return missing(name);
        openxr::XrGraphicsRequirementsD3DKHR out{};
        out.type = type;
        const openxr::XrResult r = ask(runtime_->instance, system_, &out);
        if (!openxr::succeeded(r)) return runtime_->failure(name, r);
        luid_ = XrLuid{out.adapterLuid.lowPart, out.adapterLuid.highPart};
        gpu::Device* dev = device();
        if (!dev) return {};
        const gpu::GpuIdentity& gpu = dev->info().gpu;
        return xr_same_adapter(gpu.luidValid, {gpu.luidLow, gpu.luidHigh}, *luid_, device_name(),
                               dxgi_adapter_name(*luid_));
    }

    // OpenGL and OpenGL ES: a lowest and a highest version, and the context current on this thread.
    Result<void> gl_requirements() {
        const bool es = api_ == XrApi::OpenGLES;
        const char* name = es ? "xrGetOpenGLESGraphicsRequirementsKHR" : "xrGetOpenGLGraphicsRequirementsKHR";
        const auto ask = function<openxr::PFN_xrGetGraphicsRequirementsKHR>(name);
        if (!ask) return missing(name);
        static_assert(sizeof(openxr::XrGraphicsRequirementsOpenGLKHR) ==
                      sizeof(openxr::XrGraphicsRequirementsOpenGLESKHR));
        openxr::XrGraphicsRequirementsOpenGLKHR out{};  // the two have one layout
        out.type =
            es ? openxr::XR_TYPE_GRAPHICS_REQUIREMENTS_OPENGL_ES_KHR : openxr::XR_TYPE_GRAPHICS_REQUIREMENTS_OPENGL_KHR;
        const openxr::XrResult r = ask(runtime_->instance, system_, &out);
        if (!openxr::succeeded(r)) return runtime_->failure(name, r);
        glBinding_ = nullptr;
        gpu::Device* dev = device();
        if (!dev || !is_gl_device(*dev)) return {};
        Result<const void*> binding = xr::gl_binding(gl_);
        if (!binding) return binding.error();
        glBinding_ = *binding;
        return {};
    }

    Result<void> vulkan_requirements() {
        const bool two = runtime_->lookup("xrCreateVulkanInstanceKHR") != nullptr;
        const bool one = runtime_->lookup("xrGetVulkanInstanceExtensionsKHR") != nullptr;
        gpu::Device* dev = device();
        // A device that exists and was not made through the runtime can only be shared by XR_KHR_vulkan_enable.
        if (dev && !madeByRuntime_ && !one)
            return Error{"The OpenXR runtime " + runtime_->name +
                             " can only use a Vulkan device it made itself (XR_KHR_vulkan_enable2), and the game's "
                             "device exists already",
                         kAdapterHint};
        enable2_ = two && (!dev || madeByRuntime_);
        const char* name = enable2_ ? "xrGetVulkanGraphicsRequirements2KHR" : "xrGetVulkanGraphicsRequirementsKHR";
        const auto ask = function<openxr::PFN_xrGetGraphicsRequirementsKHR>(name);
        if (!ask) return missing(name);
        openxr::XrGraphicsRequirementsVulkanKHR out{};
        out.type = openxr::XR_TYPE_GRAPHICS_REQUIREMENTS_VULKAN_KHR;
        const openxr::XrResult r = ask(runtime_->instance, system_, &out);
        if (!openxr::succeeded(r)) return runtime_->failure(name, r);
        if (!dev || dev->info().backend != gpu::Backend::Vulkan) return {};

        const gpu::NativeDevice native = dev->native();
        const std::uint32_t major = (native.apiVersion >> 22) & 0x7fu, minor = (native.apiVersion >> 12) & 0x3ffu;
        const std::uint64_t needMajor = out.minApiVersionSupported >> 48;
        const std::uint64_t needMinor = (out.minApiVersionSupported >> 32) & 0xffffu;
        if (major < needMajor || (major == needMajor && minor < needMinor))
            return Error{"The headset's runtime needs Vulkan " + std::to_string(needMajor) + "." +
                             std::to_string(needMinor) + " and the game's device is " + std::to_string(major) + "." +
                             std::to_string(minor),
                         "update the graphics driver"};
        if (!madeByRuntime_) {
            const std::vector<std::string> enabled = dev->native_extensions();
            std::string lacking;
            for (const char* list : {"xrGetVulkanInstanceExtensionsKHR", "xrGetVulkanDeviceExtensionsKHR"})
                for (const std::string& wanted : vulkan_extensions(list))
                    if (std::find(enabled.begin(), enabled.end(), wanted) == enabled.end() &&
                        !in_vulkan_core(wanted, native.apiVersion))
                        lacking += (lacking.empty() ? "" : ", ") + wanted;
            if (!lacking.empty())
                return Error{"The game's Vulkan device was made without extensions the headset's runtime needs: " +
                                 lacking,
                             kAdapterHint};
        }
        const void* headset = physical_device(const_cast<void*>(native.instance));
        if (!headset)
            return Error{"The headset's runtime " + runtime_->name +
                             " names no GPU for the game's Vulkan device (xrGetVulkanGraphicsDevice failed)",
                         "restart the headset's software and try again"};
        if (headset != native.physicalDevice)
            return Error{"The headset is on another GPU (" + vulkan_device_name(native, headset) +
                             ") than the one the game draws with (" +
                             vulkan_device_name(native, native.physicalDevice) + ")",
                         kAdapterHint};
        return {};
    }

    std::vector<std::string> vulkan_extensions(const char* name) const {
        std::vector<std::string> out;
        const auto ask = function<openxr::PFN_xrGetVulkanExtensionsKHR>(name);
        std::uint32_t size = 0;
        if (!ask || !openxr::succeeded(ask(runtime_->instance, system_, 0, &size, nullptr)) || size == 0 ||
            size > 65536)
            return out;
        std::string text(size, '\0');
        if (!openxr::succeeded(ask(runtime_->instance, system_, size, &size, text.data()))) return out;
        std::string word;
        for (const char c : text) {
            if (c == ' ' || c == '\0') {
                if (!word.empty()) out.push_back(word);
                word.clear();
                if (c == '\0') break;
            } else {
                word += c;
            }
        }
        if (!word.empty()) out.push_back(word);
        return out;
    }

    void* physical_device(void* instance) const {
        void* out = nullptr;
        if (!instance) return nullptr;
        if (enable2_) {
            const auto ask = function<openxr::PFN_xrGetVulkanGraphicsDevice2KHR>("xrGetVulkanGraphicsDevice2KHR");
            openxr::XrVulkanGraphicsDeviceGetInfoKHR info{};
            info.type = openxr::XR_TYPE_VULKAN_GRAPHICS_DEVICE_GET_INFO_KHR;
            info.systemId = system_;
            info.vulkanInstance = instance;
            if (!ask || !openxr::succeeded(ask(runtime_->instance, &info, &out))) return nullptr;
        } else {
            const auto ask = function<openxr::PFN_xrGetVulkanGraphicsDeviceKHR>("xrGetVulkanGraphicsDeviceKHR");
            if (!ask || !openxr::succeeded(ask(runtime_->instance, system_, instance, &out))) return nullptr;
        }
        return out;
    }

    std::string device_name() const {
        gpu::Device* dev = device();
        if (!dev) return {};
        const gpu::GpuIdentity& gpu = dev->info().gpu;
        std::string out;
        if (dev->info().backend == gpu::Backend::Vulkan) {
            const gpu::NativeDevice native = dev->native();
            out = vulkan_device_name(native, native.physicalDevice);
        } else if (gpu.luidValid) {
            out = dxgi_adapter_name({gpu.luidLow, gpu.luidHigh});
            if (out.empty()) out = luid_text({gpu.luidLow, gpu.luidHigh});
        }
        return out.empty() ? std::string(gpu::gpu_vendor_name(gpu.vendor)) : out;
    }

    Error no_format(const std::vector<std::int64_t>& offered) const {
        const auto join = [](std::string& text, std::int64_t value) {
            text += (text.empty() ? "" : ", ") + std::to_string(value);
        };
        std::string theirs, ours;
        for (const std::int64_t value : offered) join(theirs, value);
        for (const Format& format : formats_of(api_)) join(ours, format.value);
        return Error{"The headset's runtime offers no sRGB colour format this renderer writes: it offers " +
                         (theirs.empty() ? std::string("none") : theirs) + " and the " + api_name(api_) +
                         " renderer writes " + ours,
                     "choose another graphics backend for the game, or another OpenXR runtime"};
    }

    // The images of a depth swapchain (two calls of its own enumeration).
    template <class Structure>
    static Result<std::vector<std::uint64_t>> depth_handles_as(const EnumerateImages& enumerate,
                                                               openxr::XrStructureType type) {
        const Error failed{"the headset's depth images could not be listed",
                           "restart the headset's software and try again"};
        std::uint32_t count = 0;
        if (!openxr::succeeded(enumerate(0, &count, nullptr)) || count == 0 || count > 16) return failed;
        Structure blank{};
        blank.type = type;
        std::vector<Structure> images(count, blank);
        const openxr::XrResult r =
            enumerate(count, &count, reinterpret_cast<openxr::XrSwapchainImageBaseHeader*>(images.data()));
        if (!openxr::succeeded(r) || count > images.size()) return failed;
        std::vector<std::uint64_t> out;
        for (std::uint32_t i = 0; i < count; ++i) out.push_back(static_cast<std::uint64_t>(images[i].image));
        return out;
    }

    Result<std::vector<std::uint64_t>> depth_handles(const EnumerateImages& enumerate) const {
        if (api_ == XrApi::Vulkan)
            return depth_handles_as<openxr::XrSwapchainImageVulkanKHR>(enumerate,
                                                                       openxr::XR_TYPE_SWAPCHAIN_IMAGE_VULKAN_KHR);
        if (api_ == XrApi::OpenGLES)
            return depth_handles_as<openxr::XrSwapchainImageOpenGLESKHR>(enumerate,
                                                                         openxr::XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_ES_KHR);
        return depth_handles_as<openxr::XrSwapchainImageOpenGLKHR>(enumerate,
                                                                   openxr::XR_TYPE_SWAPCHAIN_IMAGE_OPENGL_KHR);
    }

    // One swapchain per eye. The one place that chooses the layout of the images.
    Result<void> make_swapchains(int width, int height) {
        destroy_images();
        for (XrImages& eye : eyes_) {
            if (Result<void> r = make_eye(eye, width, height); !r) {
                destroy_images();
                return r;
            }
        }
        width_ = width;
        height_ = height;
        return {};
    }

    Result<void> make_eye(XrImages& eye, int width, int height) {
        gpu::Device* dev = device();
        if (!dev) return Error{"There is no graphics device to draw the headset's images with", ""};
        XrImageDesc desc;
        desc.format = format_.value;
        desc.pixel = format_.pixel;
        desc.width = width;
        desc.height = height;
        return make_xr_images(api_, *runtime_, session_, *dev, desc, eye);
    }

    // The depth swapchains, made when a frame first brings a depth, and an image of each. False: the frame goes
    // without; a runtime that refuses them is not asked again in this session.
    bool acquire_depth(gpu::Device& dev, std::array<u32, 2>& index) {
        for (XrImages& one : depth_) {
            if (!one.images.empty()) continue;
            XrImageDesc desc;
            desc.format = depthFormat_;
            desc.pixel = gpu::PixelFormat::Depth;
            desc.usage =
                openxr::XR_SWAPCHAIN_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT | openxr::XR_SWAPCHAIN_USAGE_SAMPLED_BIT;
            desc.width = width_;
            desc.height = height_;
            if (Result<void> r = make_xr_images(api_, *runtime_, session_, dev, desc, one); !r) {
                refuse_depth("the headset's runtime gave no depth swapchain: " + r.error().to_string());
                return false;
            }
        }
        for (std::size_t i = 0; i < depth_.size(); ++i) {
            const Result<u32> acquired = depth_[i].chain.acquire(queue_lock());
            if (!acquired || *acquired >= depth_[i].views.size()) {
                for (std::size_t k = 0; k < i; ++k) release(depth_[k]);
                refuse_depth(acquired ? std::string("the runtime gave a depth image it does not have")
                                      : acquired.error().to_string());
                return false;
            }
            index[i] = *acquired;
        }
        return true;
    }

    // No depth for the rest of the session: the pictures go on without it.
    void refuse_depth(const std::string& why) {
        depthRefused_ = why;
        log(LogLevel::Warn, "xr", "the headset gets no depth layer: " + why);
        gpu::Device* dev = device();
        if (dev)
            if (Result<void> r = dev->wait_idle(); !r) log(LogLevel::Warn, "xr", r.error().to_string());
        for (XrImages& one : depth_) destroy_xr_images(dev, one);
    }

    void destroy_images() {
        gpu::Device* dev = device();
        // Nothing of the GPU's work may still use them.
        if (dev && !eyes_[0].images.empty()) {
            if (Result<void> r = dev->wait_idle(); !r) log(LogLevel::Warn, "xr", r.error().to_string());
        }
        for (XrImages& eye : eyes_) destroy_xr_images(dev, eye);
        for (XrImages& one : depth_) destroy_xr_images(dev, one);
        depthSent_ = false;
        for (openxr::XrCompositionLayerProjectionView& view : projectionViews_) view.next = nullptr;
        width_ = height_ = 0;
        submitted_ = 0;
    }

    bool release(XrImages& eye) {
        const std::unique_lock<std::mutex> queue = queue_lock();
        return static_cast<bool>(eye.chain.release());
    }

    // A frame without images: the next one makes new swapchains, and after kFailureLimit in a row it stops.
    void failed(const std::string& why) {
        if (failures_ == 0) log(LogLevel::Warn, "xr", "a frame did not reach the headset: " + why);
        ++failures_;
        stale_ = true;
        if (failures_ == kFailureLimit) stop(why);
    }

    void stop(const std::string& why) {
        stopped_ = "the headset gets no more images until XR is started again: " + why;
        log(LogLevel::Error, "xr", stopped_);
    }

    // The layers of a frame, the lowest first: the two eyes, then what goes over them.
    void push_layers(const xr::FrameLayers& frame, std::vector<const openxr::XrCompositionLayerBaseHeader*>& out) {
        if (submitted_ == 0) return;
        projection_ = {};
        projection_.type = openxr::XR_TYPE_COMPOSITION_LAYER_PROJECTION;
        projection_.space = frame.space;
        // Seeing through: the images' alpha, premultiplied, is where the scene covers the real world.
        if (frame.blendAlpha) projection_.layerFlags = openxr::XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT;
        projection_.viewCount = static_cast<std::uint32_t>(projectionViews_.size());
        projection_.views = projectionViews_.data();
        out.push_back(reinterpret_cast<const openxr::XrCompositionLayerBaseHeader*>(&projection_));
        quads_.push(frame.space, runtime_ && runtime_->has(openxr::XR_KHR_COMPOSITION_LAYER_CYLINDER_EXTENSION_NAME),
                    out);
    }

    const XrApi api_;
    Renderer* renderer_ = nullptr;
    xr::Runtime* runtime_ = nullptr;
    openxr::XrSystemId system_{};
    openxr::XrSession session_{};
    std::optional<XrLuid> luid_;
    bool enable2_ = false;        // Vulkan: XR_KHR_vulkan_enable2 is the path in use
    bool madeByRuntime_ = false;  // Vulkan: the device was made through it

    openxr::XrGraphicsBindingD3D11KHR d3d11_{};
    openxr::XrGraphicsBindingD3D12KHR d3d12_{};
    openxr::XrGraphicsBindingVulkanKHR vulkan_{};
    xr::GlBinding gl_{};
    const void* glBinding_ = nullptr;

    std::array<XrImages, 2> eyes_{};
    std::array<XrImages, 2> depth_{};  // the depth of each eye (XR_KHR_composition_layer_depth)
    XrQuadLayers quads_;               // the layers over the eyes
    std::int64_t depthFormat_ = 0;     // 0: the runtime offers none
    std::string depthRefused_;         // why this session gets no depth ("" = it may)
    bool depthSent_ = false;           // the views of the projection layer carry the depth
    std::array<openxr::XrCompositionLayerDepthInfoKHR, 2> depthInfos_{};
    std::vector<gpu::Image> depthImages_;  // the runtime's depth swapchain, imported, and the views of it
    std::vector<gpu::View> depthViews_;
    Format format_{};
    std::string gpuName_;
    int width_ = 0, height_ = 0, maxWidth_ = 0, maxHeight_ = 0;
    double firstScale_ = 1.0;      // set_first_size_scale
    std::uint64_t submitted_ = 0;  // the eye pictures the images hold (EyePictures::serial)
    bool stale_ = false;           // the swapchains are remade before the next images
    int failures_ = 0;             // frames in a row whose images could not be had
    std::string stopped_;          // why no frame reaches the headset any more, after kFailureLimit of them

    std::array<openxr::XrCompositionLayerProjectionView, 2> projectionViews_{};
    openxr::XrCompositionLayerProjection projection_{};
};

}  // namespace

std::optional<XrApi> xr_api_of(GpuBackend backend) {
    gpu::Backend real = gpu::Backend::Recording;
    switch (backend) {
        case GpuBackend::Default: real = gpu::built_sokol_backend(); break;
        case GpuBackend::Gl: real = gpu::Backend::Gl; break;
        case GpuBackend::D3d11: real = gpu::Backend::D3d11; break;
        case GpuBackend::D3d12: real = gpu::Backend::D3d12; break;
        case GpuBackend::Vulkan: real = gpu::Backend::Vulkan; break;
        default: break;
    }
    switch (real) {
        case gpu::Backend::Gl: return XrApi::OpenGL;
#if defined(__ANDROID__)
        // A desktop build with OpenGL ES draws through EGL, which has no binding there.
        case gpu::Backend::Gles3: return XrApi::OpenGLES;
#endif
        case gpu::Backend::D3d11: return XrApi::D3d11;
        case gpu::Backend::D3d12: return XrApi::D3d12;
        case gpu::Backend::Vulkan: return XrApi::Vulkan;
        default: break;
    }
    return std::nullopt;
}

Result<void> xr_same_adapter(bool deviceLuidValid, XrLuid device, XrLuid headset, std::string_view deviceName,
                             std::string_view headsetName) {
    if (!deviceLuidValid || device == headset) return {};
    const std::string theirs = headsetName.empty() ? luid_text(headset) : std::string(headsetName);
    const std::string ours = deviceName.empty() ? luid_text(device) : std::string(deviceName);
    return Error{"The headset is on another GPU (" + theirs + ") than the one the game draws with (" + ours + ")",
                 kAdapterHint};
}

#if defined(__EMSCRIPTEN__)
std::shared_ptr<XrGraphics> make_xr_graphics(XrApi) { return nullptr; }
#else
std::shared_ptr<XrGraphics> make_xr_graphics(XrApi api) { return std::make_shared<Graphics>(api); }
#endif

}  // namespace fa::render
