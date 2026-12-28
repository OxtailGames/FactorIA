// The Image panel's "Light" preview: the canvas picture lit by a layer used as its normal map, made on a thread of its own
// from copies taken here, and made again when the picture, the layer or the lamp changes. Nothing is written.
#pragma once

#include <cstdint>
#include <memory>
#include <string>

#include "background_job.h"
#include "fa/core/image.h"
#include "fa/tooling/image_normal.h"

namespace fa::editor {

class ImageModel;

class ImageLight {
public:
    // Not threaded: the picture is made before update() returns (tests; a project that is not the VFS root).
    explicit ImageLight(bool threaded) : threaded_(threaded) {}

    // One frame. The layer `normalLayer` (an index path) is drawn alone, as a Sprite.normalMap would be, and `light` shines
    // on the model's shown picture through it with the formula of the `shade` operation (fa/tooling/image_normal.h), over at
    // most `maxSide` pixels on the long side. Only a sampled copy of the shown picture is taken here (again when
    // ImageModel::revision() or `painted` changes), and the normal map is kept until the document, the frame or the layer
    // changes: a stroke in progress shows in the picture and, when it ends, in the map.
    void update(ImageModel& model, const std::string& normalLayer, const NormalLight& light, int maxSide,
                std::uint64_t painted);
    void clear();
    const Image& picture() const { return lit_; }         // empty until the first one comes, or see why()
    std::uint64_t revision() const { return revision_; }  // changes when picture() gives a different picture
    const std::string& why() const { return why_; }       // why there is no picture: the layer does not exist or draw
    bool busy() const { return job_.valid(); }

private:
    struct Made {
        std::string normalKey, error;
        std::shared_ptr<const Image> normal;
        Image lit;
    };
    void take(Made made);
    void fail(const std::string& why);

    bool threaded_ = true;
    BackgroundJob<Made> job_;
    std::string asked_, baseKey_, normalKey_, normalError_, why_;
    std::shared_ptr<const Image> base_, normal_;  // at the preview's size
    Image lit_;
    std::uint64_t revision_ = 0;
};

}  // namespace fa::editor
