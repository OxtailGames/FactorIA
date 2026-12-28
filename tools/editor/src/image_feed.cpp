#include "image_feed.h"

#include <algorithm>
#include <memory>
#include <utility>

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
    gesture_ = fast_ = foreign_ = false;
    touched_.resize(0, 0);
    toBlend_.resize(0, 0);
    lost_.resize(0, 0);
    kept_.clear();
}

void ImageFeed::ask(ImageModel& model) {
    asked_ = model.picture_serial();
    composer_.submit(model.picture_job());
}

void ImageFeed::keep_tile(const Image& from, const ImagePixelRect& rect) {
    const int cols = (from.width + kImageTile - 1) / kImageTile;
    const std::size_t tile = std::size_t(rect.y / kImageTile) * cols + rect.x / kImageTile;
    auto [it, fresh] = kept_.try_emplace(tile);
    if (!fresh) return;
    const int x = rect.x / kImageTile * kImageTile, y = rect.y / kImageTile * kImageTile;
    const int w = std::min(kImageTile, from.width - x), h = std::min(kImageTile, from.height - y);
    it->second.resize(std::size_t(w) * h * 4);
    for (int row = 0; row < h; ++row)
        std::copy_n(&from.rgba[(std::size_t(y + row) * from.width + x) * 4], std::size_t(w) * 4,
                    &it->second[std::size_t(row) * w * 4]);
}

void ImageFeed::take_picture(ImageModel& model, ImageComposed& r, bool gesture) {
    same_size(lost_, r.picture.width, r.picture.height);
    lost_.merge(r.changed);
    if (r.serial < model.shown_serial()) return;  // the model drew a newer one meanwhile
    Image& shown = model.shown_picture();
    const bool sameSize = shown.width == r.picture.width && shown.height == r.picture.height &&
                          touched_.width() == shown.width && touched_.height() == shown.height;
    if (gesture) kept_.clear();
    // A composite that comes while rectangles are blended: what the gesture painted stays on screen (the old blend is carried
    // over) and is blended again, a budget at a time, over the new picture.
    if (gesture && fast_ && sameSize) {
        ImageTiles carry = touched_;
        ImagePixelRect t;
        while (carry.take(t)) {
            keep_tile(r.picture, t);
            for (int y = t.y; y < t.y + t.h; ++y) {
                const std::size_t at = (std::size_t(y) * shown.width + t.x) * 4;
                std::copy_n(&shown.rgba[at], std::size_t(t.w) * 4, &r.picture.rgba[at]);
            }
        }
    }
    if (!model.adopt_picture(r.serial, std::move(r.base), std::move(r.picture))) return;
    shownRevision_ = model.revision();
    picture_.resize(shown.width, shown.height);
    picture_.mark(lost_);
    if (touched_.width() == shown.width && touched_.height() == shown.height) {
        picture_.mark(touched_);
        if (gesture && fast_) toBlend_.merge(touched_);
    }
    if (foreign_) picture_.mark_all();  // `changed` is against the composer's last picture, not against the model's
    foreign_ = false;
    lost_.clear();
    if (!gesture) touched_.clear();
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
        take_picture(model, *r, gesture);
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
    } else if (!shown.empty() && (touched_.width() != shown.width || touched_.height() != shown.height)) {
        // The gesture began before there was a picture: what it painted until now was not noted, so all of it is blended.
        touched_.resize(shown.width, shown.height);
        touched_.mark_all();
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
        // What surrounds the layer changed since the shown picture was composed: a new one is blended over when it comes.
        if (!model.picture_current() && model.picture_serial() != asked_ && !composer_.picture_busy()) ask(model);
    } else {
        if (fast_) {  // the rectangles stopped serving (onion skin, another layer): from here on whole pictures
            fast_ = false;
            toBlend_.clear();
            asked_ = 0;
        }
        // a layer with effects, a move of a whole layer: the worker draws the whole picture, latest state first
        if (model.picture_serial() != asked_ && !composer_.picture_busy()) ask(model);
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
        if (!kept_.empty()) ++painted_;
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
        foreign_ = true;
    }
    shownRevision_ = model.revision();
    take_results(model, gesture);

    const std::string key = model.stack_key();
    if (!key.empty() && key != stackAsked_ && !gesture) {
        if (auto plan = model.stack_plan()) {
            stackAsked_ = key;
            plan->spent = std::make_shared<ImageStack>(std::exchange(stack_, {}));  // of no use with another key
            composer_.submit(std::move(*plan));
        }
    }
    if (gesture) {
        gesture_frame(model, key);
    } else {
        end_gesture(model);
        if (model.picture_dirty() && model.picture_serial() != asked_) ask(model);
    }
    // an unthreaded composer has its result at once
    take_results(model, gesture);

    Image& shown = model.shown_picture();
    const bool sized = !shown.empty() && shown.width == picture_.width() && shown.height == picture_.height();
    if (gesture && fast_ && sized) {
        const auto source = model.live_source();
        const std::size_t budget = kComposePixels / std::max<std::size_t>(1, stack_.levels.size());
        ImagePixelRect r;
        while (source && blended_ < budget && toBlend_.take(r)) {
            keep_tile(shown, r);
            compose_live_rect(stack_, *source->pixels, source->x, source->y, r, shown);
            picture_.mark(r);
            blended_ += std::size_t(r.w) * r.h;
        }
        if (blended_ > 0) ++painted_;
    }
    if (sized) picture_.upload(shown, kUploadPixels);
    return picture_.pending() || (gesture && fast_ && toBlend_.any());
}

}  // namespace fa::editor
