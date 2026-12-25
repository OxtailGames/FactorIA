#pragma once

// The pictures of the WorldCanvases (fa/scene/world_canvas.h; docs/UI_WORLD.md): the widgets under each one are drawn into an
// image of its own, only when what they would draw changed, and the world samples that image on the canvas's rectangle.

#include <cstdint>
#include <memory>
#include <vector>

#include "frame.h"
#include "render_internal.h"

namespace fa::render {

struct CanvasImage {
    int w = 0, h = 0, levels = 0;
    int failedW = 0, failedH = 0;  // a size the images could not be made at
    Target draw;  // level 0 with its depth, premultiplied by alpha (the items are blended over transparent black)
    std::vector<Target> half;  // [k - 1]: level k, premultiplied (what the level below was averaged into)
    std::vector<Target> mips;  // [k]: mip k of `image` as a colour attachment (only colorAtt, format and size are set)
    gpu::Image image{};        // the mip chain the world samples: straight alpha, stored top row first on every backend
    TextureAsset asset;        // `image` as a texture
    std::unique_ptr<MeshAsset> mesh;  // the rectangle (Assets::canvas_mesh), made again when its shape changes
    Vec2 meshSize{};
    float meshRadius = 0.0f;
    bool meshDoubleSided = false;
    std::uint64_t hash = 0;  // of what was drawn (canvas_hash)
    bool drawn = false;      // `image` holds the picture of `hash`
    std::uint64_t seen = 0;  // the last frame (Impl::canvasSerial) its canvas was in the world drawn
};

// A canvas of the frame being drawn.
struct CanvasWork {
    Entity entity;
    CanvasImage* image = nullptr;
};

// A hash of everything the screen-space items of `f` would draw (vertices, textures, state). `always`: something in them
// changes with no difference here (a render target, a video, a material or an effect driven by the shader's clock), so the
// canvas is drawn every frame.
std::uint64_t canvas_hash(const Frame& f, unsigned atlasEpoch, bool& always);

}  // namespace fa::render
