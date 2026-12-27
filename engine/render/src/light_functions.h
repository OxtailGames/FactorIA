// Light functions (Light.function, docs/rendering/RENDERING_LIGHT_FUNCTIONS.md): a light's picture drawn by a material
// of kind "light" into a tile of the light atlas and read by every shader as a cookie. This is the part without a GPU:
// which tile each picture takes and which tiles have to be drawn now. renderer_light_functions.cpp draws them.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"

namespace fa::render {

inline constexpr int kLightFunctionDrawsPerFrame = 16;  // animated pictures redrawn per frame at most
inline constexpr int kMaxLightFunctionTiles = 32;       // different pictures of spot and directional lights
inline constexpr int kMaxLightFunctionCubes = 8;        // different pictures of point lights (six faces each)
inline constexpr int kLightFunctionUb = 1;              // the binding of light_function_params

// The mode of light_function_params.tile.z (light_func_common.glsl).
enum class LightFunctionShape : std::uint8_t { Spot = 0, Directional = 1, Point = 2 };

// The uniform block light_function_params of light_func_common.glsl.
struct LightFunctionParams {
    float tile[4];    // xy: the tile's origin in texels, z: the shape, w: tan of a spot's outer half angle
    float time[4];    // x: seconds of the engine's clock
    float cspace[4];  // x: 1 when the scene's colour space is linear
};

// What one picture is made of: lights that ask for the same share one tile.
struct LightFunctionContent {
    std::string material;  // normalized project path
    std::string params;    // the light's functionParams, dumped
    LightFunctionShape shape = LightFunctionShape::Spot;
    float tanOuter = 0.0f;  // spot only
    bool linear = false;
    bool cube() const { return shape == LightFunctionShape::Point; }
    bool operator==(const LightFunctionContent&) const = default;
};

struct LightFunctionSlot {
    LightFunctionContent what;
    Json params;                   // the values behind what.params
    std::uint64_t lastUsed = 0;    // the frame that asked for it last
    std::uint64_t drawnAt = 0;     // order of the last draw: the oldest is redrawn first
    std::uint64_t generation = 0;  // the material's generation when it was drawn
    int drawnBake = -1;            // the atlas image (LightAtlas::bakes) the tile was drawn into; -1: never
    float drawnTime = 0.0f;
};

// A picture a view shows this frame, with what decides whether it is still good.
struct LightFunctionWanted {
    int slot = -1;
    std::uint64_t generation = 0;  // the material's generation now
    bool animated = false;         // the material reads the time
};

class LightFunctionSlots {
public:
    // The slot of `content`: the one that holds it, else one of the same size nobody used in this frame or the one
    // before, else a new one, else (all of that size taken) the oldest one nobody used yet in this frame. -1 when every
    // one of that size was asked for in this frame.
    int request(const LightFunctionContent& content, const Json& params, std::uint64_t frame);
    const LightFunctionSlot& slot(int index) const { return slots_[std::size_t(index)]; }
    int size() const { return int(slots_.size()); }
    // The slot's key in the light atlas.
    static std::string key(int index) { return "fn" + std::to_string(index); }

    // The slots to draw now: every one of `wanted` that has no picture yet in atlas image `bake` (or an older build of
    // its material), then the animated ones drawn at another time, the oldest first, while the total stays within
    // kLightFunctionDrawsPerFrame (`already` = drawn earlier in this frame). Marks them drawn.
    std::vector<int> take_due(const std::vector<LightFunctionWanted>& wanted, int bake, float time, int already);

private:
    std::vector<LightFunctionSlot> slots_;
    std::uint64_t draws_ = 0;
};

}  // namespace fa::render
