// Footprints (M109 P9d, docs/outdoors/OUTDOORS_WEATHER.md, "Footprints"): the marks a character or vehicle leaves in snow, mud and wet ground.
//
// The component only holds the settings. The marks are made by update_footprints (fa/runtime/footprints.h), one derived entity each
// (EntityInfo::streamedProxy: never saved, never listed): a Decal projected onto the ground in a 3D scene, a Sprite under the entity's
// own layer in a 2D one. They are made only while a Weather drives the world and the ground is snowy or wet enough.
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"

namespace fa {

enum class FootprintMode : std::int32_t { Feet, Tracks };

struct Footprints {
    bool enabled = true;
    FootprintMode mode = FootprintMode::Feet;
    float stride = 0.7f;     // metres of horizontal travel between two marks
    float spacing = 0.3f;    // metres between the left and the right mark (feet) or the two tracks (tracks)
    float size = 0.25f;      // metres: the width of a mark
    std::string texture;     // "" = the built-in shape of the mode
    float lifetime = 60.0f;  // seconds a mark lasts; 0 = it never fades by itself
    std::int32_t maxMarks = 64;
    float minSnow = 0.15f;    // snowCover from which the ground takes snow prints
    float minWetness = 0.4f;  // wetness from which the ground takes mud prints
    Color colorSnow{0.55f, 0.62f, 0.74f, 1.0f};
    Color colorMud{0.08f, 0.06f, 0.05f, 1.0f};
};

// The most marks of ALL the Footprints of a world together: past it the oldest mark of the world is reused.
inline constexpr int kFootprintMaxMarksTotal = 256;  // what the renderer draws of decals in a view (kMaxDecals)
inline constexpr int kFootprintMaxMarksPerComponent = 256;
// A mark made per step at most (a tiny stride on a fast entity does not make hundreds).
inline constexpr int kFootprintMaxPerStep = 4;
// Seconds of snowfall at precipitation 1 that bury a mark completely.
inline constexpr float kFootprintSnowBurySeconds = 60.0f;

// The built-in pictures (white, the alpha is the shape; the Decal's colour tints them): 0 = a shoe (toe up), 1 = a tread (cleats across).
Image footprint_image(int shape);

void register_footprints_components(TypeRegistry& registry);

}  // namespace fa
