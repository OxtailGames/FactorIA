// sprite.generate (docs/assets/ASSETS_SPRITES.md): the families of procedural pixel-art sprites and what they share.
//
// A family is a table entry: an id, a doc string, its named parameters (type, range, default) and `make`, a pure function of the
// resolved parameters and a seed that returns a picture of palette indices with its palette. No project, no files, no clock: the
// same seed and parameters give the same indices on every platform (integer arithmetic and fa::Rng only; the palette comes from
// generate_ramps, whose colours are rounded to bytes).
//
// To add a family: write its `SpriteFamily` in a new file, declare it below and add ONE line to `sprite_families()` in
// sprite_gen_core.cpp. sprite.generate and sprite.generators read only that table. A family that makes a SET of pictures
// (`creature_parts`: one per bone of a rig template) fills `makeParts` and `partNames` instead of `make`; its `out` is a folder.
#pragma once

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/tooling/palette_ramps.h"
#include "fa/tooling/pixel_art.h"

namespace fa::assets_detail {

// One named parameter of a family. `type` is "integer" (min..max), "enum" (one of `values`) or "boolean".
struct SpriteParamDef {
    std::string name;
    std::string type;
    int min = 0, max = 0, defInt = 0;  // integer
    std::vector<std::string> values;   // enum
    std::string defString;             // enum
    bool defBool = false;              // boolean
    std::string doc;
};

SpriteParamDef sprite_int_param(const char* name, int min, int max, int def, const char* doc);
SpriteParamDef sprite_enum_param(const char* name, std::vector<std::string> values, const char* def, const char* doc);
SpriteParamDef sprite_bool_param(const char* name, bool def, const char* doc);

// The resolved parameters of a call (every parameter of the family present) and the seed.
struct SpriteInput {
    Json params = Json::object();
    std::uint32_t seed = 0;
    int i(const char* name) const { return params.at(name).get<int>(); }
    bool b(const char* name) const { return params.at(name).get<bool>(); }
    std::string s(const char* name) const { return params.at(name).get<std::string>(); }
};

// What a family makes: the picture of palette indices and its palette (the colour ramps declared, so pixel_shade steps along them).
struct SpriteMade {
    IndexGrid grid;
    PixelPalette palette;
};

// One picture of a set: its name is the file's stem (`arm_upper_l`).
struct SpritePart {
    std::string name;
    SpriteMade made;
};

struct SpriteFamily {
    std::string id;
    std::string doc;
    std::vector<SpriteParamDef> params;
    SpriteMade (*make)(const SpriteInput& in) = nullptr;  // null for a family of parts
    // The side of the picture in pixels (width, height) for the resolved parameters: what `scale` multiplies.
    void (*dimensions)(const SpriteInput& in, int& width, int& height) = nullptr;
    // The version of the algorithm, recorded in every recipe as `generatorVersion`. CHANGING WHAT A FAMILY DRAWS FOR THE SAME
    // KIND, PARAMS AND SEED (an algorithm, a table, a colour) REQUIRES RAISING THIS: the golden test of sprite_generate_test.cpp
    // fails until the new hashes are put in with the new version.
    int version = 1;
    // A family of parts (optional): the pictures of the set, and their names alone (cheap: assets.regenerate lists the files a recipe
    // writes from it). `out` of such a call is a folder under assets/ and `<out>/<name>.png` is each file.
    std::vector<SpritePart> (*makeParts)(const SpriteInput& in) = nullptr;
    std::vector<std::string> (*partNames)(const SpriteInput& in) = nullptr;
};

// The table, in the order sprite.generators lists it; nullptr when `id` is not a family.
const std::vector<const SpriteFamily*>& sprite_families();
const SpriteFamily* find_sprite_family(const std::string& id);
std::vector<std::string> sprite_family_ids();

// Checks `given` (the `params` object of a call; null = none) against the family: an unknown key, a wrong type or a value out of
// range is an argument error naming "/params/<name>" with the range and "did you mean". Returns every parameter, defaults filled in.
Json sprite_resolve_params(const char* command, const SpriteFamily& family, const Json& given);

// The family's table as JSON for sprite.generators.
Json sprite_family_json(const SpriteFamily& family);

// The names of the parts of a family of parts for `resolvedParams` (empty for a family of one picture).
std::vector<std::string> sprite_part_names(const SpriteFamily& family, const Json& resolvedParams);

// Runs the family. The seed is mixed with the family id, so two families given the same seed do not draw the same noise.
SpriteMade sprite_make(const SpriteFamily& family, const Json& resolvedParams, std::uint32_t seed);

// ---- helpers of the families (sprite_gen_core.cpp) --------------------------------------------------------------------------

Rng sprite_rng(std::uint32_t seed, const char* salt);
int sprite_isqrt(std::int64_t v);  // floor(sqrt(v)), exact

// The colours every family may use next to its ramps (named, in no ramp).
struct SpriteExtras {
    int white = 0, ink = 0, gold = 0, ember = 0, rose = 0;
};
// Appends the ramps of `spec` to `pal` (declared in pal.ramps, named "ramp<R>_<S>") and returns the number of the first one.
int sprite_add_ramps(PixelPalette& pal, const RampSpec& spec);
SpriteExtras sprite_add_extras(PixelPalette& pal);
// Hues: `base` (or one drawn from the seed when negative) and `count` of them evenly around the circle.
std::vector<double> sprite_hues(Rng& rng, int base, int count);
// The palette index of step `step` (0 = darkest) of ramp `ramp`.
inline int sprite_ramp_index(const PixelPalette& pal, int ramp, int step) {
    const auto& r = pal.ramps[std::size_t(ramp)];
    return r[std::size_t(std::clamp(step, 0, int(r.size()) - 1))];
}

// Keeps the 8-connected piece of opaque pixels that holds (sx, sy), or the largest one when that pixel is transparent; returns the
// pixels removed. A symmetric picture whose centre is opaque stays symmetric.
int sprite_keep_component(IndexGrid& g, int sx, int sy);
// Fills the transparent pixels that no path of transparent pixels connects to the picture's edge, with `colour`.
int sprite_fill_holes(IndexGrid& g, int colour);
// The pixels (non-zero = body) the shading may change: everything opaque except where `skip` is set.
PixelMask sprite_mask_of(const IndexGrid& g, const std::vector<std::uint8_t>& skip);

// A picture of one palette index per pixel, the shape of every opaque pixel of `g`.
Image sprite_render(const SpriteMade& made, int scale);

// The parameters every family shares by name: hue, shades, outline, shade.
SpriteParamDef sprite_hue_param();
SpriteParamDef sprite_shades_param();
SpriteParamDef sprite_outline_param();
SpriteParamDef sprite_shade_param();
// Outlines (RampDarkest, outside the shape) and shades (light from `lightDegrees`) as the parameters say.
void sprite_finish(SpriteMade& made, const SpriteInput& in, double lightDegrees,
                   const std::vector<std::uint8_t>& skipShade);

// The families (one per file).
extern const SpriteFamily kCreatureFamily, kFishFamily, kShipFamily, kPlantFamily, kFaceFamily, kCreaturePartsFamily;

}  // namespace fa::assets_detail
