// The layer thumbnails of the Image panel: one layer of a document drawn alone and small, and the stamp that says when it
// has to be drawn again.
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/tooling/image_doc.h"

namespace fa::editor {

inline constexpr int kLayerThumbSide = 128;  // the long side of the canvas in a thumbnail

// `layer` of the document `shell` (the document without its layers) alone on the canvas (visible, opaque, unclipped),
// at most `maxSide` pixels on the canvas's long side. Pixels, indexed and fill layers without masks, adjustments or
// effects, and groups of those, are scaled down first and composed small; any other layer is composed at full size.
// Empty when it does not draw. Runs on a worker: `options.keepProjectRoot` must be set.
Image image_layer_thumb(const ImageDocument& shell, const ImageLayer& layer, const ImageRenderOptions& options,
                        int maxSide = kLayerThumbSide);

// What the whole document gives every thumbnail (canvas size, frame, palette, background), for image_layer_stamp().
std::uint64_t image_layer_seed(const ImageDocument& doc, int frame);

// Changes when the thumbnail of the layer whose JSON is `layer` may look different: its JSON, the project files the
// JSON names (their time and size) and `seed` (image_layer_seed()).
std::uint64_t image_layer_stamp(const Json& layer, const std::string& projectDir, std::uint64_t seed);

}  // namespace fa::editor
