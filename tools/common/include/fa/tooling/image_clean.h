// Cleaning rough pictures: find the pixel grid of "pixel art" that is not on one, snap it to that grid, remove the halo an
// outline of a matte colour leaves, and key a flat background out (M81). Free functions on RGBA8 pictures (`fa::Image`,
// straight alpha, row 0 = top); the image.* commands, assets.check_art and the editor all call these, none calls the registry.
// Everything is deterministic: no random numbers, no clock, the same picture and options give the same bytes.
//
// Every function returns a teaching `fa::Result` error (what is wrong with the picture or the option, and the way to fix it).
#pragma once

#include <optional>
#include <string>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/palette.h"
#include "fa/core/types.h"

namespace fa {

// An 8-bit colour with alpha (the type of the palettes: fa/core/palette.h).
using Rgba8 = PaletteColor;

// ---- the pixel grid ---------------------------------------------------------------------------------------------

// The grid a picture was drawn on: art that was scaled up (a generator's "pixel art" at 1024 px with 64 art pixels across,
// or a screenshot at 3x) is made of square-ish cells of one colour. Cell sizes are in picture pixels and may be fractional.
struct PixelGrid {
    double cellWidth = 1;   // the width of one art pixel, in picture pixels
    double cellHeight = 1;  // the height of one art pixel, in picture pixels
    double offsetX = 0;     // where the first full column of cells starts, in picture pixels (0 up to cellWidth)
    double offsetY = 0;     // the same, vertically
    int columns = 0;        // how many cells fit across the picture
    int rows = 0;           // ... down the picture
    float confidence = 0;   // 0 (no grid found) to 1 (every cell edge lines up with a colour change)
    std::string method;  // how it was found: "edges" (the colour changes line up) or "frequency" (the picture repeats)

    // {cellWidth, cellHeight, offsetX, offsetY, columns, rows, confidence, method}, floats rounded to 4 digits.
    Json to_json() const;
};

struct PixelGridOptions {
    int minCell = 2;             // the smallest cell to look for, in picture pixels (1 would match every picture)
    int maxCell = 64;            // the largest cell to look for, in picture pixels (at most a quarter of the picture)
    float minConfidence = 0.5f;  // a grid below this confidence is an error ("no pixel grid found"), never a guess
};

// Finds the grid of `image`, or says why it found none (a smooth photo, a picture that is already one cell per pixel...).
Result<PixelGrid> detect_pixel_grid(const Image& image, const PixelGridOptions& options = {});

struct SnapOptions {
    float alphaThreshold =
        0.5f;             // a cell whose share of opaque picture pixels is below this is transparent (0..1, above 0)
    bool denoise = true;  // ignore stray pixels inside a cell (JPEG-like noise) when choosing its colour
};

// A picture of `grid.columns` x `grid.rows` pixels: one art pixel per cell, the dominant colour of the cell after the denoise.
// Colours are never blended, so the result has only colours the cell had.
Result<Image> snap_to_pixel_grid(const Image& image, const PixelGrid& grid, const SnapOptions& options = {});

// ---- edges and background ---------------------------------------------------------------------------------------

struct CleanEdgesOptions {
    std::optional<Rgba8>
        matte;           // the colour the picture was cut out against; found from the semi-transparent edge when empty
    float strength = 1;  // how much of the matte is taken out of the edge colours, 0 (nothing) to 1 (all of it)
    int radius = 1;      // how many pixels in from the edge are cleaned (1..8)
};

// Takes the matte colour out of the half-transparent pixels along the edge (the light or dark fringe of a sprite that was
// cut from a white or black background) and the colour of the nearest solid pixel in, keeping the alpha.
Result<Image> clean_edges(const Image& image, const CleanEdgesOptions& options = {});

struct BackgroundKeyOptions {
    std::optional<Rgba8> colour;  // the background colour; taken from the border of the picture when empty
    float tolerance = 0.1f;  // how far from `colour` a pixel may be and still be background (0..1 of the RGB range)
    float softness = 0.05f;  // the band beyond `tolerance` where alpha goes from 0 to 1 instead of cutting (0..1)
    bool contiguous = true;  // only the background that touches the border (an eye of the same colour stays)
};

struct BackgroundKeyResult {
    Image image;         // the picture with the background transparent
    Rgba8 colour;        // the background colour used (the given one, or the one found)
    float coverage = 0;  // the share of the picture that became transparent (0..1)
};

// Makes the flat background of `image` transparent.
Result<BackgroundKeyResult> remove_background(const Image& image, const BackgroundKeyOptions& options = {});

}  // namespace fa
