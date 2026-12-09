// The prefab assets.bake_directions writes with a baked sheet (`prefab`): a Sprite and a SpriteAnimator that play the sheet, a Collider2D
// from the model's footprint and a ShadowCaster2D traced from the baked silhouette, for top-down, isometric and side-view games.
#pragma once

#include <array>
#include <string>
#include <vector>

#include "assets_bake_directions.h"

namespace fa::assets_detail {

struct DirectionsPrefabOptions {
    bool enabled = false;
    std::string kind;               // "topdown", "isometric" or "side"
    std::string collider = "auto";  // "auto", "box", "circle", "capsule" or "none"
    std::string
        out;  // the prefab file ("" = next to the sheet); with `variants` it gets _<variant> before .prefab.json
};

// Reads `prefab` of the arguments of `command` (absent, null or false: not enabled). `angle` is the camera elevation, which picks the kind
// when it is not given. Throws CommandError with the JSON pointer, what is wrong and a did-you-mean.
DirectionsPrefabOptions parse_directions_prefab(const char* command, const Json& args, double angle);

// The prefab file of the sheet of `variant` ("" without variants), project-relative.
std::string directions_prefab_path(const DirectionsPrefabOptions& options, const std::string& sheetPath,
                                   const std::string& variant);

// What the recipe of a sheet records as `prefab`: the options as resolved, with this sheet's own prefab path.
Json directions_prefab_recipe(const DirectionsPrefabOptions& options, const std::string& path);

// Throws when the model has no footprint to make a collider from (a flat or a thin model, or an isometric one seen from so low
// an `angle` that its depth is foreshortened to nothing), before anything is drawn.
void check_directions_prefab_footprint(const char* command, const DirectionsPrefabOptions& options,
                                       const std::array<double, 3>& lo, const std::array<double, 3>& hi,
                                       const std::string& model, double angle);

// The prefab document (format factoria.prefab/1) of one baked sheet. `unitsPerPixel`: world units per texel (1 / the style's texelsPerUnit,
// 1 without one). Notes for the result go to `warnings`.
Json build_directions_prefab(const DirectionsPrefabOptions& options, const DirectionsSheet& sheet, double unitsPerPixel,
                             std::vector<std::string>& warnings);

}  // namespace fa::assets_detail
