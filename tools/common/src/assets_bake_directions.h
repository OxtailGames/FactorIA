// assets.bake_directions (assets_bake_directions.cpp): a 3D model drawn from N compass directions into one sprite sheet per variant.
// This header is the seam other commands build on (the prefab a baked model becomes): bake_directions_run does the whole bake and
// hands back what each sheet is, without shaping the command's result.
#pragma once

#include <array>
#include <cstdint>
#include <string>
#include <vector>

#include "assets_internal.h"

namespace fa::assets_detail {

// One sheet the command wrote: the sprite sheet of one variant of the model.
struct DirectionsSheet {
    std::string variant;  // the name from `variants`; empty when the call had none
    std::string path;     // the PNG, project-relative
    Json sheet;           // the `sheet` entry recorded in assets.json (clips, directions, baked)
    Json knobs;           // {knob: value} of the model as it was drawn (an empty object for a glTF)
    std::array<double, 3> boundsMin{}, boundsMax{};  // the model's box in its own units (bind pose), before it turns
    std::array<double, 2> pivot{};      // where the model stands on the ground in the cell, 0..1 from the top-left
    int cellWidth = 0, cellHeight = 0;  // pixels of one cell
    double fps = 12;
    std::vector<std::string> directions;  // the compass names, in the order they were drawn
    std::vector<std::string> clips;       // the clips of the sheet entry ("<clip>_<direction>")
    double angle = 30;                    // the camera elevation, degrees
    bool pixelArt = false;                // the sheet was baked with `pixelSize`
    double pixelsPerUnit = 0;  // cell pixels per unit of the model's own space (at the look-at point: the ground point)
    double footprintRoundness =
        0;  // largest (x/a)^2 + (z/b)^2 of the vertices over the box's half extents: 1 round, 2 a box
    std::vector<std::uint8_t>
        silhouette;  // cellWidth x cellHeight, 1 where the first clip's first frame, from any direction, is solid; only with `prefab`
    std::string prefab;  // the prefab written next to the sheet (project-relative); empty without `prefab`
};

struct DirectionsBake {
    std::vector<DirectionsSheet> sheets;
    std::vector<std::string> warnings;
    std::string image;  // the absolute path of the first sheet, for the result's $image
};

// The compass names of `count` directions (1, 2, 4, 8 or 16), clockwise as the contract lists them, and the yaw in degrees the model
// turns to face each one (0 = towards the camera, 90 = to the right of the picture).
std::vector<std::string> direction_names(int count);
std::vector<double> direction_yaws(int count);

// Bakes with the arguments of the command (already known to be an object; they are checked here). Needs the GPU of this process:
// the command itself delegates to a child process when this one already holds the graphics device. Throws CommandError.
DirectionsBake bake_directions_run(const std::string& projectDir, const Json& args);

}  // namespace fa::assets_detail
