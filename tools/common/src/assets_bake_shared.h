// What the commands that bake a world the engine draws into a sprite sheet share (assets.bake_sheet, assets.bake_directions): the pixels
// the GPU leaves on a transparent clear, the temporary scene file and the child process that owns a graphics device of its own.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/image.h"

namespace fa::assets_detail {

constexpr int kBleedAlpha = 48;  // pixels with less alpha than this take the colour of the solid pixels around them

struct Crop {  // the pixels a frame drew (premultiplied, as the GPU left them) and where they sit on the canvas
    int x0 = 0, y0 = 0, w = 0, h = 0;
    std::vector<std::uint8_t> rgba;
    bool empty() const { return w == 0; }
};

// The box of the pixels `img` drew (any channel not zero) into `out`; `out` stays empty when nothing was drawn.
void tight_crop(const Image& img, Crop& out);

// A temporary file that is removed when this goes out of scope.
struct TempScene {
    stdfs::path file;
    ~TempScene();
};

// Premultiplied RGBA (what the GPU leaves on a transparent clear) to straight alpha. Additive blending adds light to the colour
// and leaves the alpha, so a pixel brighter than its alpha takes the brightest channel as its alpha (a glow stays visible).
void unpremultiply(const std::uint8_t* in, std::uint8_t* out);

// A pixel with little alpha cannot hold its colour in 8 premultiplied bits, so it comes out dark and, filtered with its solid
// neighbours, draws a dark halo. Those pixels (and the empty ones next to them) take the average colour of the solid pixels
// within two pixels instead; their alpha is kept.
void bleed_colour(Image& img);

double round6(double v);

// A process has one graphics device and this one already has it: the same command (`command`, called with `args`) in a
// `factoria call` child, which has its own. Throws the CommandError the child answered with.
Json bake_in_child(const std::string& projectDir, const Json& args, const char* command);

}  // namespace fa::assets_detail
