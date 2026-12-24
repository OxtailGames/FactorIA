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

// Everything a test says to the runtime. Events reach the program through xrPollEvent, in order.
struct Control {
    // Back to the defaults: a connected headset, OpenXR 1.1, XR_MND_headless, the head at (0, 1.6, 0).
    void (*reset)();
    // "headset" (1: connected), "auto" (1: the session states follow the calls on their own), "apiMinor" (0 or 1),
    // "rejectApi11", "runtimeApiMajor", "negotiate" (the XrResult of the negotiation), "interfaceVersion",
    // "stage" (1: has a STAGE space), "additive" (1: only the additive blend mode), "mono" (1: no stereo view),
    // "tracked" (0: poses valid but not tracked), "badPose" (1: poses that are not numbers).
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
