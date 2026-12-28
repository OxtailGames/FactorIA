// Composing the Image panel's picture off the main thread, and recomposing only a rectangle while a layer is painted.
//
// A whole composite (the document opened, an edit made) runs on a worker: one at a time, the newest request wins. While a gesture
// changes one layer, what is under and over that layer does not change: they are composed once into an ImageStack, and each frame
// the changed rectangle is blended from three pictures, whatever the number of layers.
#pragma once

#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/image.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/image_paint.h"
#include "image_picture.h"

namespace fa::editor {

// What a worker needs to draw the picture as ImageModel::picture() would now.
struct ImagePictureJob {
    std::uint64_t serial = 0;  // ImageModel::picture_serial() when it was made
    ImageDocument doc;
    std::map<std::string, Image> pictures;  // ImageRenderOptions::pictures
    ImageRenderOptions options;             // `pictures` and `cancel` are set by the composer
};

// The documents under and over the edited layer, and under and over each group that holds it (innermost first).
struct ImageStackPlan {
    struct Level {
        ImageDocument below, above;
        float opacity = 1;  // of the layer (or group) between them
        ImageBlend blend = ImageBlend::Normal;
    };
    std::string key;  // names the document, the layer and the frame it was made for
    std::vector<Level> levels;
    ImageRenderOptions options;
};

struct ImageStack {
    struct Level {
        Image below, above;  // empty: nothing there
        float opacity = 1;
        ImageBlend blend = ImageBlend::Normal;
    };
    std::string key;
    std::vector<Level> levels;
};

// Composes the pictures of `plan`. nullopt when one cannot be drawn (the caller composes whole pictures instead).
std::optional<ImageStack> build_image_stack(ImageStackPlan& plan);

// Writes into the rectangle `rect` of `out` (the canvas) the stack with `source` as the edited layer: `source` lies with its
// top-left pixel at canvas (x, y) and is transparent elsewhere.
void compose_live_rect(const ImageStack& stack, const Image& source, int x, int y, const ImagePixelRect& rect,
                       Image& out);

struct ImageComposed {
    bool isStack = false;
    std::uint64_t serial = 0;
    Image picture;
    ImageTiles changed;  // what differs from the picture composed before this one (all of it for the first)
    std::optional<ImageStack> stack;
    std::string stackKey;
    std::string error, warnings;
    double milliseconds = 0;
};

class ImageComposer {
public:
    // Not threaded: every submit composes before it returns (tests; a project that is not the VFS root).
    explicit ImageComposer(bool threaded) : threaded_(threaded) {}
    ~ImageComposer();
    ImageComposer(const ImageComposer&) = delete;
    ImageComposer& operator=(const ImageComposer&) = delete;

    void submit(ImagePictureJob job);
    void submit(ImageStackPlan plan);
    // The oldest finished result.
    std::optional<ImageComposed> take();
    bool picture_busy() const;
    bool busy() const;
    // Forgets what is asked for and what came: another document. A composite that runs is told to give up.
    void reset();

private:
    ImageComposed run(ImagePictureJob& job);
    ImageComposed run(ImageStackPlan& plan);
    void start();
    void loop();

    bool threaded_ = true;
    mutable std::mutex mutex_;
    std::condition_variable wake_;
    std::thread thread_;
    std::optional<ImagePictureJob> pictureJob_;
    std::optional<ImageStackPlan> stackJob_;
    std::vector<ImageComposed> done_;
    Image previous_;  // the last picture composed (the worker's)
    std::atomic<bool> cancel_{false};
    std::uint64_t generation_ = 0;
    bool running_ = false, runningPicture_ = false, quit_ = false, forget_ = false;
};

}  // namespace fa::editor
