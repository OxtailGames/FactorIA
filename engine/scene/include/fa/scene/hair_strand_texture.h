// A strand texture for hair cards, drawn by code (no image file, no trained model): a card's u runs across it and v runs from the root
// (row 0, the top of the picture) to the tip. The picture is RGBA8 and is meant to be used as the card's material layers:
//   A = the strand alpha (many thin strands with soft edges, clumped, the strands thinning and fading towards the tip),
//   R, G = the flow direction of the strand under the pixel, encoded as 0.5 + 0.5 * d, in the frame the hair shader decodes it in: x along
//          the mesh tangent (growing u, across the card) and y along the bitangent, which is the direction of growing v with v UP, so
//          y points towards the ROOT of a card (v = 0) and the strand's direction towards the tip has y < 0. The shader reads it from the
//          normal map's RG when `hairFlowMap` is on. It is a unit vector with a small per-strand wobble, so the highlight breaks up,
//   B = the tone of the strand (0.5 is the middle; each clump and each strand has its own), to multiply the hair colour with.
// Which image goes where: the strand picture is for the NORMAL MAP slot with `hairFlowMap` (it also carries the alpha). Used as a base
// colour it would tint the hair purple and green (its R and G are the flow), so draw the base colour with make_hair_strand_color_texture:
// grey tone with the same alpha, which the caller tints with the material's colour. Without a flow map, leave the normal map out and turn the
// highlight along the strand with `anisotropyRotation` 90 (the mesh tangent runs across the card).
// The picture tiles across u (the strands wrap at the sides). The same options give the same bytes on every platform: the randomness is a
// hash of the seed and the strand number, the trigonometry is fa::det.
#pragma once

#include <cstdint>

#include "fa/core/image.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr int kHairTextureMinSize = 8;
inline constexpr int kHairTextureMaxSize = 4096;
inline constexpr int kHairTextureMaxStrands = 512;

struct HairTextureOptions {
    int width = 256;   // pixels across the card (u); kHairTextureMinSize..kHairTextureMaxSize
    int height = 256;  // pixels from the root to the tip (v)
    int strands = 24;  // strands across the width; 1..kHairTextureMaxStrands and at most `width` / 2
    int clumps = 6;    // groups of neighbouring strands that share a bend and a tone; 1..strands
    std::uint32_t seed = 0;
    float rootAlpha = 1;   // the alpha of a strand at the root (0..1)
    float tipAlpha = 0;    // the alpha at the tip (0..1); strands also thin out towards it
    float wobble = 0.35f;  // 0..1: how much the strands bend (0 = straight, parallel to v)
};

// Draws the strand picture. Fails (with what to change) for a size, strand or clump count outside the ranges, or alphas outside 0..1.
Result<Image> make_hair_strand_texture(const HairTextureOptions& options);

// The base-colour picture of a strand picture: RGB = the tone of the strand (B) as grey, A = the strand alpha.
Image make_hair_strand_color_texture(const Image& strand);

}  // namespace fa
