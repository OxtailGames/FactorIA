// The graphics part of the OpenXR API the engine calls (XR_KHR_D3D11_enable, XR_KHR_D3D12_enable,
// XR_KHR_vulkan_enable, XR_KHR_vulkan_enable2 and XR_KHR_opengl_enable), declared by hand like openxr.h: no header of
// the OpenXR SDK, of Direct3D, of Vulkan or of OpenGL is included, so every backend's part compiles on every platform.
// The handles of the graphics APIs are pointers or integers of the same size and alignment as theirs.
#pragma once

#include <cstddef>
#include <cstdint>

#include "fa/platform/openxr.h"

namespace fa::openxr {

inline constexpr const char* XR_KHR_D3D11_ENABLE_EXTENSION_NAME = "XR_KHR_D3D11_enable";
inline constexpr const char* XR_KHR_D3D12_ENABLE_EXTENSION_NAME = "XR_KHR_D3D12_enable";
inline constexpr const char* XR_KHR_VULKAN_ENABLE_EXTENSION_NAME = "XR_KHR_vulkan_enable";
inline constexpr const char* XR_KHR_VULKAN_ENABLE2_EXTENSION_NAME = "XR_KHR_vulkan_enable2";
inline constexpr const char* XR_KHR_OPENGL_ENABLE_EXTENSION_NAME = "XR_KHR_opengl_enable";
inline constexpr const char* XR_KHR_OPENGL_ES_ENABLE_EXTENSION_NAME = "XR_KHR_opengl_es_enable";

// Windows' LUID.
struct XrAdapterLuid {
    std::uint32_t lowPart;
    std::int32_t highPart;
};

struct XrGraphicsBindingD3D11KHR {
    XrStructureType type;
    const void* next;
    void* device;  // ID3D11Device*
};
struct XrSwapchainImageD3D11KHR {
    XrStructureType type;
    void* next;
    void* texture;  // ID3D11Texture2D*
};
// XrGraphicsRequirementsD3D11KHR and ...D3D12KHR are the same layout.
struct XrGraphicsRequirementsD3DKHR {
    XrStructureType type;
    void* next;
    XrAdapterLuid adapterLuid;
    std::int32_t minFeatureLevel;  // D3D_FEATURE_LEVEL
};
struct XrGraphicsBindingD3D12KHR {
    XrStructureType type;
    const void* next;
    void* device;  // ID3D12Device*
    void* queue;   // ID3D12CommandQueue*
};
struct XrSwapchainImageD3D12KHR {
    XrStructureType type;
    void* next;
    void* texture;  // ID3D12Resource*
};

// A Vulkan non-dispatchable handle (VkImage): a pointer on 64 bits, a 64-bit integer elsewhere; 64 bits either way.
// Dispatchable handles (VkInstance, VkPhysicalDevice, VkDevice) are pointers.
struct XrGraphicsBindingVulkanKHR {  // the same structure with XR_KHR_vulkan_enable2
    XrStructureType type;
    const void* next;
    void* instance;
    void* physicalDevice;
    void* device;
    std::uint32_t queueFamilyIndex;
    std::uint32_t queueIndex;
};
struct XrSwapchainImageVulkanKHR {
    XrStructureType type;
    void* next;
    std::uint64_t image;  // VkImage
};
struct XrGraphicsRequirementsVulkanKHR {
    XrStructureType type;
    void* next;
    XrVersion minApiVersionSupported;
    XrVersion maxApiVersionSupported;
};
// vkGetInstanceProcAddr and the Vk*CreateInfo / VkAllocationCallbacks structures are passed as untyped pointers.
using PFN_fa_vkVoidFunction = void (*)();
struct XrVulkanInstanceCreateInfoKHR {
    XrStructureType type;
    const void* next;
    XrSystemId systemId;
    XrFlags64 createFlags;
    PFN_fa_vkVoidFunction pfnGetInstanceProcAddr;
    const void* vulkanCreateInfo;
    const void* vulkanAllocator;
};
struct XrVulkanDeviceCreateInfoKHR {
    XrStructureType type;
    const void* next;
    XrSystemId systemId;
    XrFlags64 createFlags;
    PFN_fa_vkVoidFunction pfnGetInstanceProcAddr;
    void* vulkanPhysicalDevice;
    const void* vulkanCreateInfo;
    const void* vulkanAllocator;
};
struct XrVulkanGraphicsDeviceGetInfoKHR {
    XrStructureType type;
    const void* next;
    XrSystemId systemId;
    void* vulkanInstance;
};

struct XrGraphicsBindingOpenGLWin32KHR {
    XrStructureType type;
    const void* next;
    void* hDC;
    void* hGLRC;
};
struct XrGraphicsBindingOpenGLXlibKHR {
    XrStructureType type;
    const void* next;
    void* xDisplay;
    std::uint32_t visualid;
    void* glxFBConfig;
    unsigned long glxDrawable;  // an XID
    void* glxContext;
};
struct XrSwapchainImageOpenGLKHR {
    XrStructureType type;
    void* next;
    std::uint32_t image;  // a texture name
};
struct XrGraphicsRequirementsOpenGLKHR {
    XrStructureType type;
    void* next;
    XrVersion minApiVersionSupported;
    XrVersion maxApiVersionSupported;
};

// XR_KHR_opengl_es_enable on Android: the handles are EGL's (EGLDisplay, EGLConfig, EGLContext).
struct XrGraphicsBindingOpenGLESAndroidKHR {
    XrStructureType type;
    const void* next;
    void* display;
    void* config;
    void* context;
};
struct XrSwapchainImageOpenGLESKHR {
    XrStructureType type;
    void* next;
    std::uint32_t image;  // a texture name
};
struct XrGraphicsRequirementsOpenGLESKHR {
    XrStructureType type;
    void* next;
    XrVersion minApiVersionSupported;
    XrVersion maxApiVersionSupported;
};

// The extension functions, looked up with Runtime::lookup.
using PFN_xrGetGraphicsRequirementsKHR = XrResult(FA_XRAPI_PTR*)(XrInstance, XrSystemId, void* requirements);
using PFN_xrGetVulkanExtensionsKHR = XrResult(FA_XRAPI_PTR*)(XrInstance, XrSystemId, std::uint32_t capacity,
                                                             std::uint32_t* count, char* names);
using PFN_xrGetVulkanGraphicsDeviceKHR = XrResult(FA_XRAPI_PTR*)(XrInstance, XrSystemId, void* vkInstance,
                                                                 void** vkPhysicalDevice);
using PFN_xrGetVulkanGraphicsDevice2KHR = XrResult(FA_XRAPI_PTR*)(XrInstance, const XrVulkanGraphicsDeviceGetInfoKHR*,
                                                                  void** vkPhysicalDevice);
using PFN_xrCreateVulkanInstanceKHR = XrResult(FA_XRAPI_PTR*)(XrInstance, const XrVulkanInstanceCreateInfoKHR*,
                                                              void** vkInstance, std::int32_t* vkResult);
using PFN_xrCreateVulkanDeviceKHR = XrResult(FA_XRAPI_PTR*)(XrInstance, const XrVulkanDeviceCreateInfoKHR*,
                                                            void** vkDevice, std::int32_t* vkResult);

#define FA_XR_GFX_SIZE(type, size64, size32)                                                                           \
    static_assert(sizeof(type) == (sizeof(void*) == 8 ? (size64) : (size32)), "layout of " #type)
#define FA_XR_GFX_AT(type, member, at64, at32)                                                                         \
    static_assert(offsetof(type, member) == (sizeof(void*) == 8 ? (at64) : (at32)), "layout of " #type "." #member)

FA_XR_GFX_SIZE(XrAdapterLuid, 8, 8);
FA_XR_GFX_SIZE(XrGraphicsBindingD3D11KHR, 24, 12);
FA_XR_GFX_AT(XrGraphicsBindingD3D11KHR, device, 16, 8);
FA_XR_GFX_SIZE(XrSwapchainImageD3D11KHR, 24, 12);
FA_XR_GFX_AT(XrSwapchainImageD3D11KHR, texture, 16, 8);
FA_XR_GFX_SIZE(XrGraphicsRequirementsD3DKHR, 32, 20);
FA_XR_GFX_AT(XrGraphicsRequirementsD3DKHR, adapterLuid, 16, 8);
FA_XR_GFX_AT(XrGraphicsRequirementsD3DKHR, minFeatureLevel, 24, 16);
FA_XR_GFX_SIZE(XrGraphicsBindingD3D12KHR, 32, 16);
FA_XR_GFX_AT(XrGraphicsBindingD3D12KHR, queue, 24, 12);
FA_XR_GFX_SIZE(XrSwapchainImageD3D12KHR, 24, 12);
FA_XR_GFX_SIZE(XrGraphicsBindingVulkanKHR, 48, 28);
FA_XR_GFX_AT(XrGraphicsBindingVulkanKHR, device, 32, 16);
FA_XR_GFX_AT(XrGraphicsBindingVulkanKHR, queueIndex, 44, 24);
FA_XR_GFX_SIZE(XrSwapchainImageVulkanKHR, 24, 16);
FA_XR_GFX_AT(XrSwapchainImageVulkanKHR, image, 16, 8);
FA_XR_GFX_SIZE(XrGraphicsRequirementsVulkanKHR, 32, 24);
FA_XR_GFX_AT(XrGraphicsRequirementsVulkanKHR, minApiVersionSupported, 16, 8);
FA_XR_GFX_SIZE(XrVulkanInstanceCreateInfoKHR, 56, 40);
FA_XR_GFX_AT(XrVulkanInstanceCreateInfoKHR, pfnGetInstanceProcAddr, 32, 24);
FA_XR_GFX_AT(XrVulkanInstanceCreateInfoKHR, vulkanAllocator, 48, 32);
FA_XR_GFX_SIZE(XrVulkanDeviceCreateInfoKHR, 64, 40);
FA_XR_GFX_AT(XrVulkanDeviceCreateInfoKHR, vulkanPhysicalDevice, 40, 28);
FA_XR_GFX_AT(XrVulkanDeviceCreateInfoKHR, vulkanAllocator, 56, 36);
FA_XR_GFX_SIZE(XrVulkanGraphicsDeviceGetInfoKHR, 32, 24);
FA_XR_GFX_AT(XrVulkanGraphicsDeviceGetInfoKHR, vulkanInstance, 24, 16);
FA_XR_GFX_SIZE(XrGraphicsBindingOpenGLWin32KHR, 32, 16);
FA_XR_GFX_AT(XrGraphicsBindingOpenGLWin32KHR, hGLRC, 24, 12);
// An XID is `unsigned long`, 32 bits on 64-bit Windows, where this structure is never used.
#if !defined(_WIN32)
FA_XR_GFX_SIZE(XrGraphicsBindingOpenGLXlibKHR, 56, 28);
FA_XR_GFX_AT(XrGraphicsBindingOpenGLXlibKHR, glxFBConfig, 32, 16);
FA_XR_GFX_AT(XrGraphicsBindingOpenGLXlibKHR, glxContext, 48, 24);
#endif
FA_XR_GFX_SIZE(XrSwapchainImageOpenGLKHR, 24, 12);
FA_XR_GFX_SIZE(XrGraphicsRequirementsOpenGLKHR, 32, 24);
FA_XR_GFX_SIZE(XrGraphicsBindingOpenGLESAndroidKHR, 40, 20);
FA_XR_GFX_AT(XrGraphicsBindingOpenGLESAndroidKHR, context, 32, 16);
FA_XR_GFX_SIZE(XrSwapchainImageOpenGLESKHR, 24, 12);
FA_XR_GFX_SIZE(XrGraphicsRequirementsOpenGLESKHR, 32, 24);

#undef FA_XR_GFX_SIZE
#undef FA_XR_GFX_AT

}  // namespace fa::openxr
