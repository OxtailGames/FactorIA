#include "image_feed.h"

#include <algorithm>

#include "image_model.h"

namespace fa::editor {

namespace {
void same_size(ImageTiles& tiles, int width, int height) {
    if (tiles.width() != width || tiles.height() != height) tiles.resize(width, height);
}
}  // namespace

void ImageFeed::reset() {
    composer_.reset();
    stack_ = ImageStack{};
    stackAsked_.clear();
    error_.clear();
    asked_ = shownRevision_ = 0;
    gesture_ = fast_ = false;
    touched_.resize(0, 0);
    toBlend_.resize(0, 0);
    lost_.resize(0, 0);
    kept_.clear();
}

void ImageFeed::take_results(ImageModel& model, bool gesture) {
    while (auto r = composer_.take()) {
        if (r->isStack) {
            if (r->stack && r->stack->key == stackAsked_) stack_ = std::move(*r->stack);
            continue;
        }
        compositeMs_ = r->milliseconds;
        if (!r->error.empty()) {
            error_ = "Cannot draw the picture: " + r->error;
            continue;
        }
        error_.clear();
        same_size(lost_, r->picture.width, r->picture.height);
        lost_.merge(r->changed);
        // Not shown while the gesture blends its own rectangles: a later composite follows the gesture's end.
        if (gesture && fast_) continue;
        model.adopt_picture(r->serial, std::move(r->picture));
        shownRevision_ = model.revision();
        const Image& shown = model.shown_picture();
        picture_.resize(shown.width, shown.height);
        picture_.mark(lost_);
        if (touched_.width() == shown.width && touched_.height() == shown.height) picture_.mark(touched_);
        lost_.clear();
        if (!gesture) touched_.clear();
    }
}

void ImageFeed::gesture_frame(ImageModel& model, const std::string& key) {
    Image& shown = model.shown_picture();
    if (!gesture_) {
        gesture_ = true;
        fast_ = false;
        docRevision_ = model.doc_revision();
        kept_.clear();
        touched_.resize(shown.width, shown.height);
        toBlend_.resize(shown.width, shown.height);
    }
    const std::vector<ImagePixelRect> rects = model.advance_live();
    for (const ImagePixelRect& r : rects) touched_.mark(r);
    const bool fast = model.live_source() && !key.empty() && stack_.key == key && !shown.empty() &&
                      toBlend_.width() == shown.width && toBlend_.height() == shown.height;
    if (fast) {
        if (!fast_) {
            toBlend_.merge(touched_);  // what was missed while the stack was being made
        } else {
            for (const ImagePixelRect& r : rects) toBlend_.mark(r);
        }
        fast_ = true;
    } else if (model.picture_serial() != asked_ && !composer_.picture_busy()) {
        // a layer with effects, a move of a whole layer: the worker draws the whole picture, latest state first
        asked_ = model.picture_serial();
        composer_.submit(model.picture_job());
    }
}

void ImageFeed::end_gesture(ImageModel& model) {
    if (!gesture_) return;
    gesture_ = false;
    // given up (Escape, a refused edit): the document did not change, so the tiles go back to what they were
    Image& shown = model.shown_picture();
    if (model.doc_revision() == docRevision_ && shown.width == picture_.width() && shown.height == picture_.height()) {
        const int cols = (shown.width + kImageTile - 1) / kImageTile;
        for (const auto& [tile, pixels] : kept_) {
            const int x = int(tile % std::size_t(cols)) * kImageTile, y = int(tile / std::size_t(cols)) * kImageTile;
            const int w = std::min(kImageTile, shown.width - x), h = std::min(kImageTile, shown.height - y);
            for (int row = 0; row < h; ++row)
                std::copy_n(&pixels[std::size_t(row) * w * 4], std::size_t(w) * 4,
                            &shown.rgba[(std::size_t(y + row) * shown.width + x) * 4]);
            picture_.mark({x, y, w, h});
        }
    }
    kept_.clear();
    toBlend_.clear();
    fast_ = false;
}

bool ImageFeed::update(ImageModel& model) {
    picture_.collect();
    blended_ = 0;
    const std::string path = model.is_open() ? model.path() : std::string();
    if (path != path_) {
        reset();
        picture_.clear();
        path_ = path;
    }
    if (path.empty() || !model.valid()) {
        picture_.clear();
        return false;
    }
    const bool gesture = model.stroking() || model.moving() || model.transforming();
    // the model drew the picture itself (a command that reads pixels): everything is sent again
    if (model.revision() != shownRevision_ && !model.shown_picture().empty()) {
        picture_.resize(model.shown_picture().width, model.shown_picture().height);
        picture_.mark_all();
    }
    shownRevision_ = model.revision();
    take_results(model, gesture);

    const std::string key = model.stack_key();
    if (!key.empty() && key != stackAsked_ && !gesture) {
        if (auto plan = model.stack_plan()) {
            stackAsked_ = key;
            composer_.submit(std::move(*plan));
        }
    }
    if (gesture) {
        gesture_frame(model, key);
    } else {
        end_gesture(model);
        if (model.picture_dirty() && model.picture_serial() != asked_) {
            asked_ = model.picture_serial();
            composer_.submit(model.picture_job());
        }
    }
    // an unthreaded composer has its result at once
    take_results(model, gesture);

    Image& shown = model.shown_picture();
    const bool sized = !shown.empty() && shown.width == picture_.width() && shown.height == picture_.height();
    if (gesture && fast_ && sized) {
        const auto source = model.live_source();
        const std::size_t budget = kComposePixels / std::max<std::size_t>(1, stack_.levels.size());
        const int cols = (shown.width + kImageTile - 1) / kImageTile;
        ImagePixelRect r;
        while (source && blended_ < budget && toBlend_.take(r)) {
            const std::size_t tile = std::size_t(r.y / kImageTile) * cols + r.x / kImageTile;
            auto [it, fresh] = kept_.try_emplace(tile);
            if (fresh) {
                const int x = r.x / kImageTile * kImageTile, y = r.y / kImageTile * kImageTile;
                const int w = std::min(kImageTile, shown.width - x), h = std::min(kImageTile, shown.height - y);
                it->second.resize(std::size_t(w) * h * 4);
                for (int row = 0; row < h; ++row)
                    std::copy_n(&shown.rgba[(std::size_t(y + row) * shown.width + x) * 4], std::size_t(w) * 4,
                                &it->second[std::size_t(row) * w * 4]);
            }
            compose_live_rect(stack_, *source->pixels, source->x, source->y, r, shown);
            picture_.mark(r);
            blended_ += std::size_t(r.w) * r.h;
        }
    }
    if (sized) picture_.upload(shown, kUploadPixels);
    return picture_.pending() || (gesture && fast_ && toBlend_.any());
}

}  // namespace fa::editor
