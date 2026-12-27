// Texture streaming by mip level (docs/assets/ASSETS_STREAMING.md): what a project asks for (`render.textureStreaming` of
// factoria.json) and what the renderer reports about it.
#pragma once

#include <cstdint>
#include <string_view>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::render {

struct TextureStreamingSettings {
    bool enabled = false;
    int budgetMB = 512;        // video memory of the streamed textures on desktop
    int mobileBudgetMB = 256;  // ... on Android and iOS
    int webBudgetMB = 192;     // ... in a web build
    bool operator==(const TextureStreamingSettings&) const = default;
};
inline constexpr int kTextureStreamingMinMB = 16, kTextureStreamingMaxMB = 65536;

// The budget of the platform this binary was built for.
int texture_streaming_platform_budget_mb(const TextureStreamingSettings& s);

// {"enabled", "budgetMB", "mobileBudgetMB", "webBudgetMB"} (all four always present).
Json texture_streaming_to_json(const TextureStreamingSettings& s);
// Reads the keys of `j` over the defaults. An error names the place (`where` + "/key"), what is wrong and how to fix it.
Result<TextureStreamingSettings> parse_texture_streaming_settings(const Json& j, std::string_view where);

struct TextureStreamingStats {
    bool enabled = false;
    int textures = 0;                 // streamed textures that are loaded
    std::uint64_t residentBytes = 0;  // their images on the GPU now
    std::uint64_t wantedBytes = 0;    // what they would take with every wanted level
    std::uint64_t budgetBytes = 0;
    std::uint64_t swaps = 0;  // images replaced since the start
    int pending = 0;          // textures whose levels are not the ones they should have yet
    int failed = 0;           // textures whose file could not be read: they keep the levels they have
};

// Virtual texturing (docs/assets/ASSETS_VIRTUAL_TEXTURES.md), as `render.stats` reports it.
struct VirtualTextureStats {
    bool paging = false;    // pages are streamed; false: every virtual texture is a whole copy of at most 4096 pixels
    int textures = 0;       // loaded virtual textures
    int building = 0;       // page files being made
    int residentPages = 0;  // in the atlases
    int wantedPages = 0;    // what the last frame's feedback asked for
    int missingPages = 0;   // of them, not resident and not on their way (the set does not fit, or just asked)
    int loadingPages = 0;
    int capacityPages = 0;
    std::uint64_t uploads = 0;    // pages put in the atlases since the start
    std::uint64_t evictions = 0;  // pages that made room since the start
    std::uint64_t atlasBytes = 0;
    std::uint64_t coarseBytes = 0;    // the small whole copies (shadows, clipped shadows and rays read them)
    int failed = 0;                   // pages that could not be read
    std::uint64_t feedbackReads = 0;  // feedback images read back since the start
};

}  // namespace fa::render
