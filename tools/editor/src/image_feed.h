// Keeps the Image panel's canvas picture up to date with its ImageModel, a frame at a time: whole composites are asked of the
// worker, a gesture's changed rectangles are blended here, and the textures receive what changed, all within per-frame budgets.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "image_compose.h"
#include "image_picture.h"

namespace fa::editor {

class ImageModel;

class ImageFeed {
public:
    // Budgets of one frame, in pixels: what is blended for a gesture (divided by the depth of the stack) and what is sent.
    static constexpr std::size_t kComposePixels = 160 * 1024;
    static constexpr std::size_t kUploadPixels = 1024 * 1024;

    explicit ImageFeed(PictureStore& store, bool threaded = true, int maxTexture = 4096)
        : picture_(store, maxTexture), composer_(threaded) {}

    // One frame. True while there is work left that needs another frame (a result from the worker wakes the app by itself).
    bool update(ImageModel& model);
    const ImagePicture& picture() const { return picture_; }
    // Changes when this class writes into the model's shown picture (a gesture's rectangles, or their return when it is
    // given up): with ImageModel::revision(), "the picture on screen is another one".
    std::uint64_t painted() const { return painted_; }
    ImageComposer& composer() { return composer_; }  // tests
    bool composing() const { return composer_.busy(); }  // a whole composite or a stack is on its way
    bool live() const { return fast_; }                  // the gesture is composed by rectangles
    const std::string& error() const { return error_; }
    double last_composite_ms() const { return compositeMs_; }
    std::size_t blended_last_frame() const { return blended_; }

private:
    void reset();
    void take_results(ImageModel& model, bool gesture);
    void gesture_frame(ImageModel& model, const std::string& key);
    void ask(ImageModel& model);
    void take_picture(ImageModel& model, ImageComposed& r, bool gesture);
    void keep_tile(const Image& from, const ImagePixelRect& rect);
    void end_gesture(ImageModel& model);

    ImagePicture picture_;
    ImageComposer composer_;
    ImageStack stack_;
    std::string path_, stackAsked_, error_;
    std::uint64_t asked_ = 0, shownRevision_ = 0, docRevision_ = 0;
    bool gesture_ = false, fast_ = false;
    std::uint64_t painted_ = 0;
    bool foreign_ = false;  // the shown picture was drawn by the model, not by the composer
    ImageTiles touched_;                                     // every tile the gesture changed
    ImageTiles toBlend_;                                     // of those, what is still to blend
    ImageTiles lost_;                                        // changes of composites that were not shown
    std::map<std::size_t, std::vector<std::uint8_t>> kept_;  // tiles of the picture without the gesture's blend
    double compositeMs_ = 0;
    std::size_t blended_ = 0;
};

}  // namespace fa::editor
