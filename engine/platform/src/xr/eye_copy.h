// The engine's two eye pictures copied into textures a system compositor owns (Apple's Compositor Services on visionOS):
// one Metal pass a view, which turns the pictures' sRGB values linear for an sRGB target, the engine's depth into the
// compositor's reverse-Z depth and, in a mixed immersion, a covered picture's alpha into the room's. Metal, so Apple
// only (eye_copy_apple.mm); the tests run it on macOS.
#pragma once

#include <array>
#include <memory>
#include <string>

#include "fa/platform/xr.h"

namespace fa::xr::eye_copy {

// Where one view goes: a slice of one of the textures, in the logical pixels of its rate map when it has one.
struct View {
    u32 texture = 0;
    u32 slice = 0;
    double x = 0, y = 0, width = 0, height = 0;
};

struct Targets {
    // id<MTLTexture>: colour (BGRA8 sRGB) and depth (32-bit float) by texture index. One texture with a slice a view
    // (layered), or one a view (dedicated).
    std::array<void*, 2> color{};
    std::array<void*, 2> depth{};
    std::array<void*, 2> rateMap{};  // id<MTLRasterizationRateMap> of that texture, or null
    std::array<View, 2> views{};
    u32 viewCount = 2;
    float nearZ = 0.1f, farZ = 100.0f;  // the depth range the compositor was told (metres)
    bool mixed = false;                 // the room is behind: EyeImages::covered and frames with no picture show it
};

// How far in front of the eyes a picture without depth is said to be (metres).
inline constexpr float kFlatDistance = 2.0f;

class Copier {
public:
    explicit Copier(void* device);  // id<MTLDevice>
    ~Copier();
    Copier(const Copier&) = delete;
    Copier& operator=(const Copier&) = delete;

    // Encodes the passes into `commandBuffer` (id<MTLCommandBuffer>). Without colour pictures (EyeImages::color null)
    // the targets are cleared: black, or the room in a mixed immersion. False with `error` set when Metal refuses.
    bool encode(void* commandBuffer, const Targets& targets, const EyeImages& images, std::string& error);

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa::xr::eye_copy
