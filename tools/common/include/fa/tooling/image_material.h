// The maps of a material worked out from one picture of its surface: what image.to_material writes
// (docs/images/IMAGES_TO_MATERIAL.md). Pure functions of pixels: no files, no project, the same picture gives the same
// bytes (all math is IEEE arithmetic and fa::det).
//
// A picture does not say how deep, how rough or how lit its surface is. Everything here is an estimate from brightness,
// and each map comes with how far it can be trusted and why.
#pragma once

#include <array>
#include <cstddef>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/types.h"

namespace fa {

// The longest side of a map. A larger picture is scaled down to it.
inline constexpr int kImageMaterialMaxSize = 2048;

enum class MaterialMapKind { Albedo, Height, Normal, Roughness, Occlusion };
inline constexpr std::size_t kMaterialMapCount = 5;
// "albedo", "height", "normal", "roughness", "occlusion", in the order of MaterialMapKind.
const char* material_map_name(MaterialMapKind kind);

struct MaterialMap {
    Image image;           // RGBA8, opaque; height, roughness and occlusion are grey
    float confidence = 0;  // 0..1, two decimals
    std::vector<std::string> reasons;
};

struct ImageMaterialOptions {
    int size = 0;       // the longest side of the maps; 0 = the picture's own, at most kImageMaterialMaxSize
    bool tile = true;   // the maps repeat without a seam (make_seamless, image_synth.h)
    float roughnessMin = 0.5f, roughnessMax = 0.9f;  // every roughness value is inside
    bool invertHeight = false;  // light is deep and dark is high (light joints between dark bricks)
};

struct ImageMaterialMaps {
    std::array<MaterialMap, kMaterialMapCount> maps;
    bool cut = false;      // the tile cut was made (tile asked for and the picture at least 8 x 8)
    int edgeAdjusted = 0;  // edge pixels the cut mixed
    std::vector<std::string> warnings;

    const Image& image(MaterialMapKind kind) const { return maps[static_cast<std::size_t>(kind)].image; }
};

// albedo: the picture with its light removed (the tilt of the light across it and the large soft patches of light are
// divided out); height: several bands of its brightness, darker taken as deeper; normal: of that height
// (make_normal_map, +Y up); occlusion: how much of the sky the height around each pixel hides; roughness: the local
// contrast, inside [roughnessMin, roughnessMax].
//
// With `tile` the albedo is cut to repeat (make_seamless, once), and the other four maps are computed from that albedo
// with windows that wrap around: they line up with it pixel for pixel and have no seam of their own.
//
// Transparent parts are filled with the average colour. Errors: an empty or fully transparent picture, a cancelled
// command.
Result<ImageMaterialMaps> make_material_maps(const Image& picture, const ImageMaterialOptions& options = {});

// The material under three lights side by side (upper left, low from the right, from below): light_with_normal_map on the
// albedo darkened by the occlusion. With `repeat` each panel shows 2 x 2 copies, so a seam shows. `panelSide` is the
// longest side of a panel.
Image material_light_sheet(const ImageMaterialMaps& maps, bool repeat, int panelSide = 512);

}  // namespace fa
