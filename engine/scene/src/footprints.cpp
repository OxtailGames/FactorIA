#include "fa/scene/footprints.h"

#include <algorithm>
#include <cmath>

namespace fa {

namespace {

float soft(float d) { return std::clamp(0.5f - d, 0.0f, 1.0f); }  // d: pixels outside the edge (negative inside)

float ellipse(float x, float y, float cx, float cy, float rx, float ry) {
    const float nx = (x - cx) / rx, ny = (y - cy) / ry;
    const float d = (std::sqrt(nx * nx + ny * ny) - 1.0f) * std::min(rx, ry);
    return soft(d);
}

}  // namespace

Image footprint_image(int shape) {
    Image img;
    img.width = 32;
    img.height = 64;
    img.rgba.assign(std::size_t(img.width) * std::size_t(img.height) * 4, 255);
    for (int y = 0; y < img.height; ++y) {
        for (int x = 0; x < img.width; ++x) {
            const float px = float(x) + 0.5f, py = float(y) + 0.5f;
            float a = 0.0f;
            if (shape == 0) {  // the sole (wide, toe up) and the heel
                a = std::max(ellipse(px, py, 16.0f, 22.0f, 12.0f, 20.0f), ellipse(px, py, 16.0f, 52.0f, 8.5f, 9.0f));
            } else {  // a tread: a band with cleats across it
                const float edge = std::min(px - 3.0f, 29.0f - px);
                const float cleat = std::fmod(py, 8.0f);
                const float band = soft(-edge);
                a = band * (cleat < 5.0f ? 1.0f : 0.25f);
            }
            img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4 + 3] =
                std::uint8_t(std::lround(std::clamp(a, 0.0f, 1.0f) * 255.0f));
        }
    }
    return img;
}

void register_footprints_components(TypeRegistry& r) {
    r.add<Footprints>(
         "Footprints",
         "Put it on a character or a vehicle: while it moves over snow, mud or wet ground it leaves prints "
         "(docs/outdoors/OUTDOORS_WEATHER.md, \"Footprints\"). Needs a Weather in the scene: the prints appear only "
         "where the Weather's "
         "snowCover (snow prints) or wetness (mud prints) reach `minSnow` / `minWetness`, and a dry scene, or one with "
         "no Weather, leaves none and costs nothing. In a 3D scene a mark is a Decal projected onto the ground below "
         "the entity (a physics ray from its feet, turned to the ground's normal; no ground, no mark); with an "
         "orthographic camera it is a Sprite on the layer just under the entity's own Sprite. The marks are entities "
         "made and removed by the engine (never saved, not in the Hierarchy). A mark fades with `lifetime` and "
         "faster while it snows, and is gone when it has faded; at most `maxMarks` live per component (the oldest is "
         "reused) and 256 in the whole world. The texture is made in code, no file needed. "
         "Deterministic: no random numbers and no clock.",
         "Scene")
        .field("enabled", &Footprints::enabled, "false: no new marks, and the marks of this entity are removed.")
        .enum_field("mode", &Footprints::mode, {"feet", "tracks"},
                    "feet (default): one print every `stride` metres, alternating left and right. tracks: two "
                    "continuous tracks, a segment of `stride` metres on each side every stride (a vehicle).")
        .field("stride", &Footprints::stride,
               "Metres of horizontal travel between two marks (feet) or the length of a track segment (tracks). In a "
               "2D scene metres are pixelsPerMeter world units. Default 0.7.")
        .range(0.05f, 20)
        .field("spacing", &Footprints::spacing,
               "Metres between the left and right mark (feet), or between the two tracks (tracks). Default 0.3.")
        .range(0, 20)
        .field("size", &Footprints::size,
               "Metres: the width of a mark. A foot is twice as long as wide; a track segment is `stride` long. "
               "Default 0.25.")
        .range(0.01f, 20)
        .asset_field(
            "texture", &Footprints::texture, "texture",
            "A picture of your own for the mark, its alpha the shape, the top of the picture the way the "
            "entity goes. Empty = the built-in shape (a shoe, or a tread for tracks), made at run time as a "
            "texture of the renderer: with no renderer (a --no-graphics run) the built-in marks have no picture "
            "and are flat patches.")
        .field("lifetime", &Footprints::lifetime,
               "Seconds a mark lasts before it has faded away (it is solid for the first half). 0 = it never fades "
               "by time (snowfall still buries it, and maxMarks still reuses it). Default 60.")
        .range(0, 100000)
        .field("maxMarks", &Footprints::maxMarks,
               "At most this many marks of this component live at once; the oldest is reused first (a track segment "
               "counts as two). 1..256, default 64.")
        .range(1, kFootprintMaxMarksPerComponent)
        .field("minSnow", &Footprints::minSnow,
               "0..1: the snowCover of the Weather from which the ground takes snow prints (a darker, blue-grey, "
               "pressed look). Default 0.15.")
        .range(0, 1)
        .field("minWetness", &Footprints::minWetness,
               "0..1: the wetness of the Weather from which the ground takes mud prints (dark and soft) when there "
               "is not enough snow. Default 0.4.")
        .range(0, 1)
        .field("colorSnow", &Footprints::colorSnow, "Colour of a snow print (multiplied with the texture).")
        .field("colorMud", &Footprints::colorMud, "Colour of a mud or wet-ground print (multiplied with the texture).");
}

}  // namespace fa
