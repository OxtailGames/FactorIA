// What a drawn frame says to texture streaming: how finely each streamed texture is seen
// (docs/assets/ASSETS_STREAMING.md). Called only while streaming is on; the cost follows what is drawn.
#pragma once

#include <cstdint>
#include <vector>

#include "render_internal.h"

namespace fa::render {

struct MeshItem;

// The smallest distance in uv one unit of a mesh's surface covers (in the direction the sampler reads its level from),
// but for the 5 % of the area that is most stretched. 0: not known (no uv area on part of it), so every level.
float mesh_uv_density(const std::vector<MeshVertex>& vertices, const std::vector<std::uint32_t>& indices);

// The textures of the parts of `item` as `camera` sees it in a view `viewHeightPx` pixels high. `everyPart`: false for
// an item only a shadow map draws, where the cut out parts alone read their texture.
void want_mesh_textures(Assets& assets, const CameraInfo& camera, int viewHeightPx, const MeshItem& item,
                        bool everyPart);
// The textures of the quads of a camera `heightPx` pixels high: the world's by how finely they are seen, the
// screen's (UI) whole.
void want_quad_textures(Assets& assets, const CameraInfo& camera, int heightPx, const QuadList& world,
                        const QuadList& screen);

}  // namespace fa::render
