// How a test drives the simulated OpenXR runtime (fake_runtime.cpp, built as a shared library that is never shipped).
// The test opens the library itself, so it stays loaded and keeps its script while the engine opens and closes it.
#pragma once

#include <cstdint>

namespace fa_xr_fake {

// The graphics API only the simulated runtime has. A test's GraphicsBinding uses it to run what a real one runs:
// requirements, the binding structure, swapchains and projection layers.
inline constexpr const char* kGraphicsExtension = "XR_FA_fake_graphics";
inline constexpr std::int32_t kGraphicsBindingType = 1999999000;  // of GraphicsBindingFake::type
inline constexpr std::int32_t kSwapchainImageType = 1999999001;   // of SwapchainImageFake::type
inline constexpr std::int64_t kSwapchainFormat = 43;
struct GraphicsBindingFake {
    std::int32_t type = kGraphicsBindingType;
    const void* next = nullptr;
};
struct SwapchainImageFake {
    std::int32_t type = kSwapchainImageType;
    void* next = nullptr;
    std::uint32_t image = 0;
};
// "xrGetFakeGraphicsRequirementsFA": like a real graphics extension, a session is refused until it has been called.
inline constexpr const char* kRequirementsFunction = "xrGetFakeGraphicsRequirementsFA";

// The test's own image for one swapchain image: its native handle (a texture pointer or name, a VkImage).
using SwapchainImageMaker = std::uint64_t (*)(void* context, std::int64_t format, std::uint32_t width,
                                              std::uint32_t height);

// One layer of the last xrEndFrame, as it was submitted.
struct LayerInfo {
    int type = 0;  // XrStructureType
    std::uint64_t flags = 0;
    int eyeVisibility = 0;  // quad and cylinder
    float position[3] = {0, 0, 0}, orientation[4] = {0, 0, 0, 1};
    float width = 0, height = 0;                          // a quad's size, metres
    float radius = 0, centralAngle = 0, aspectRatio = 0;  // a cylinder's
    int rectWidth = 0, rectHeight = 0;                    // of the sub-image
    std::uint64_t image = 0;                              // the image released last into its swapchain
};

// The depth chained to a view of the last frame's projection layer (XrCompositionLayerDepthInfoKHR).
struct DepthInfo {
    float minDepth = 0, maxDepth = 0, nearZ = 0, farZ = 0;
    int rectWidth = 0, rectHeight = 0;
    std::int64_t format = 0;  // of its swapchain
    std::uint64_t image = 0;  // the image released last into it
};

// Everything a test says to the runtime. Events reach the program through xrPollEvent, in order.
struct Control {
    // Back to the defaults: a connected headset, OpenXR 1.1, XR_MND_headless, the head at (0, 1.6, 0).
    void (*reset)();
    // "headset" (1: connected), "auto" (1: the session states follow the calls on their own), "apiMinor" (0 or 1),
    // "rejectApi11", "runtimeApiMajor", "negotiate" (the XrResult of the negotiation), "interfaceVersion",
    // "stage" (1: has a STAGE space), "additive" (1: only the additive blend mode), "alpha" (1: alpha blending too), "mono" (1: no stereo view),
    // "loaderInit" (1: xrGetInstanceProcAddr gives xrInitializeLoaderKHR, as an Android runtime does),
    // "tracked" (0: poses valid but not tracked), "badPose" (1: poses that are not numbers), "eyeWidth" and
    // "eyeHeight" (1440 x 1600: the recommended image of an eye; the largest is twice it), "vulkanMinMinor".
    void (*set)(const char* key, int value);
    void (*extension)(const char* name, int offered);
    // "state" (value: XrSessionState), "sleep", "wake", "quit" (the user quits from the headset's menu),
    // "lossPending", "instanceLoss", "recentre".
    void (*act)(const char* what, int value);
    void (*actAfterFrames)(int frames, const char* what, int value);  // counted on xrEndFrame
    // The next `count` calls of a function after `skip` good ones return `result` (an XrResult). "missing:<name>"
    // as the function with any result: the runtime has no such function.
    void (*fail)(const char* function, int result, int skip, int count);
    // The head at the first frame, and how it moves each frame: position in metres, yaw in degrees around +Y.
    void (*head)(const float position[3], float yawDegrees, const float perFrame[3], float yawPerFrame);
    void (*bounds)(float width, float depth);  // of the STAGE; 0: the runtime has none
    const char* (*violations)();               // one per line: calls the specification does not allow
    int (*calls)(const char* function);        // how many times it was called
    const char* (*history)();                  // every call, one per line, events polled excluded
    int (*liveHandles)();                      // instances, sessions, spaces and swapchains not destroyed
    const char* (*applicationName)();          // of the last instance
    std::int64_t (*requestedApiVersion)();     // of the last xrCreateInstance that succeeded

    // Real graphics APIs (XR_KHR_D3D11_enable, ..._D3D12_enable, ..._vulkan_enable, ..._vulkan_enable2,
    // ..._opengl_enable, offered with extension()).
    void (*adapter)(std::uint32_t low, std::int32_t high);  // the GPU the Direct3D requirements name
    // The swapchain formats of a session with a real API, in the runtime's order (none given: an unorm format first,
    // then the sRGB one the engine takes).
    void (*formats)(const std::int64_t* list, int count);
    // Asked once per image of each swapchain made from then on. Null (the default): numbers.
    void (*images)(SwapchainImageMaker make, void* context);
    // The image released last into the swapchain of a view of the last frame's projection layer (0: no layer).
    std::uint64_t (*shown)(int view);
    // Vulkan: what xrGetVulkanInstance/DeviceExtensionsKHR answer (space separated), and the VkPhysicalDevice of
    // xrGetVulkanGraphicsDeviceKHR (null: the first one of the instance made through this runtime).
    void (*vulkanExtensions)(const char* instance, const char* device);
    void (*vulkanPhysicalDevice)(void* device);
    // The pose (x, y, z and x, y, z, w) of one view of the last frame's projection layer; false without a layer.
    bool (*layerPose)(int view, float position[3], float orientation[4]);
    // The layers of the last frame, in the order they were submitted (quads and cylinders with their values, the
    // projection layer by its type).
    int (*layerCount)();
    bool (*layer)(int index, LayerInfo* out);
    // The depth of one view of the last frame's projection layer; false when the view carries none.
    bool (*depth)(int view, DepthInfo* out);
    // Controllers, hands and eyes. "handTracking" and "eyeGaze" of set() (1) say whether the headset has them.
    void (*profile)(int hand, const char* profile);  // the profile bound to a hand (0 left, 1 right); "": none
    void (*input)(int hand, const char* component, float x, float y);  // "/input/trigger/value"; y for a stick
    // 0 left hand, 1 right hand, 2 eyes. flags: 0 lost, 1 valid but not tracked, 2 tracked.
    void (*pose)(int which, const float position[3], float yawDegrees, const float velocity[3], int flags);
    void (*joints)(int hand, const float* positions);  // 26 joints x 3 floats; null: the hand is not seen
    const char* (*haptics)();                          // "left 0.50 100000000 160" or "stop left", one per line
    const char* (*suggested)(const char* profile);     // "action=path" per binding suggested for a profile
};

using ControlFunction = const Control* (*)();
inline constexpr const char* kControlSymbol = "fa_xr_fake_control";

}  // namespace fa_xr_fake
