// M107: where the slices of a SpriteStack are in its sheet and in the world. One function the renderer (the slices it draws) and
// entity.bounds() (the box it measures) both read, so they never disagree.
#pragma once

#include "fa/scene/components.h"

namespace fa {

struct SpriteStackLayout {
    int slices = 1;        // SpriteStack.slices clamped to 1..256
    int columns = 1;       // cells per row of the sheet (>= 1)
    int rows = 1;          // rows of the sheet: ceil(slices / columns)
    float cellW = 32.0f;   // one cell of the sheet in pixels (32 x 32 when the stack has no texture)
    float cellH = 32.0f;
    Vec2 size{32, 32};     // world size of one slice (SpriteStack.size, 0 per axis = the cell's size in pixels)
    float spacing = 1.0f;  // world units between two slices along +Y (SpriteStack.spacing, 0 = one texel of the sheet)

    // Pixel rectangle of slice `k` (0 = the bottom slice) in the sheet, top-left origin: cell k % columns across, k / columns down.
    Rect cell(int k) const {
        return Rect{float(k % columns) * cellW, float(k / columns) * cellH, cellW, cellH};
    }
};

// The layout of `s` over a sheet of `texW` x `texH` pixels (0 x 0 = the stack has no texture: solid slices). A sheet is `columns`
// cells wide (0 = every slice in one row) and ceil(slices / columns) rows tall, each cell the same size. A spacing that is not a
// finite number counts as 0.
SpriteStackLayout sprite_stack_layout(const SpriteStack& s, int texW, int texH);

}  // namespace fa
