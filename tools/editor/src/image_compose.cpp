#include "image_compose.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>

#include "fa/platform/app.h"

namespace fa::editor {

namespace {

// std::lround of a value that is not negative, without the library call: this runs for every pixel of a stroke.
std::uint8_t byte_of(float v) {
    const float scaled = std::clamp(v, 0.0f, 1.0f) * 255.0f;
    const int whole = static_cast<int>(scaled);
    return static_cast<std::uint8_t>(scaled - static_cast<float>(whole) >= 0.5f ? whole + 1 : whole);
}

void read_pixel(const Image& img, int x, int y, float* p) {
    if (x < 0 || y < 0 || x >= img.width || y >= img.height) {
        p[0] = p[1] = p[2] = p[3] = 0;
        return;
    }
    const std::uint8_t* s = &img.rgba[(std::size_t(y) * img.width + x) * 4];
    for (int k = 0; k < 4; ++k) p[k] = float(s[k]) / 255.0f;
}

void read_pixel(const ImageStackSide& side, int x, int y, float* p) {
    if (x < 0 || y < 0 || x >= side.width || y >= side.height) {
        p[0] = p[1] = p[2] = p[3] = 0;
        return;
    }
    const std::size_t at = (std::size_t(y) * side.width + x) * 4;
    if (!side.deep.empty())
        for (int k = 0; k < 4; ++k) p[k] = float(side.deep[at + k]) / 65535.0f;
    else
        for (int k = 0; k < 4; ++k) p[k] = float(side.narrow[at + k]) / 255.0f;
}

void mark_changes(const Image& before, const Image& now, ImageTiles& out) {
    out.resize(now.width, now.height);
    if (before.width != now.width || before.height != now.height || before.rgba.size() != now.rgba.size()) {
        out.mark_all();
        return;
    }
    for (int ty = 0; ty < now.height; ty += kImageTile)
        for (int tx = 0; tx < now.width; tx += kImageTile) {
            const int w = std::min(kImageTile, now.width - tx), h = std::min(kImageTile, now.height - ty);
            for (int y = ty; y < ty + h; ++y) {
                const std::size_t at = (std::size_t(y) * now.width + tx) * 4;
                if (std::memcmp(&before.rgba[at], &now.rgba[at], std::size_t(w) * 4) == 0) continue;
                out.mark({tx, ty, w, h});
                break;
            }
        }
}

}  // namespace

std::optional<ImageStack> build_image_stack(ImageStackPlan& plan) {
    ImageStack out;
    out.key = plan.key;
    std::size_t deepBytes = 0;
    for (ImageStackPlan::Level& level : plan.levels) {
        ImageStack::Level l;
        l.opacity = level.opacity;
        l.blend = level.blend;
        const std::pair<const ImageDocument*, ImageStackSide*> sides[2] = {{&level.below, &l.below},
                                                                           {&level.above, &l.above}};
        for (const auto& [doc, into] : sides) {
            if (doc->layers.empty() && !doc->background) continue;
            const std::size_t bytes = std::size_t(std::max(0, doc->width)) * std::size_t(std::max(0, doc->height)) * 8;
            if (bytes <= kImageStackDeepBytes - deepBytes) {
                auto r = composite_image_document_deep(*doc, plan.options);
                if (!r.ok()) return std::nullopt;
                *into = {r->width, r->height, std::move(r->rgba), {}};
                deepBytes += bytes;
            } else {
                auto r = composite_image_document(*doc, plan.options);
                if (!r.ok()) return std::nullopt;
                *into = {r->image.width, r->image.height, {}, std::move(r->image.rgba)};
            }
        }
        out.levels.push_back(std::move(l));
    }
    return out;
}

void compose_live_rect(const ImageStack& stack, const Image& source, int x, int y, const ImagePixelRect& rect,
                       Image& out) {
    const ImagePixelRect r = rect.clipped(out.width, out.height);
    for (int cy = r.y; cy < r.y + r.h; ++cy)
        for (int cx = r.x; cx < r.x + r.w; ++cx) {
            float acc[4];
            read_pixel(source, cx - x, cy - y, acc);
            for (const ImageStack::Level& level : stack.levels) {
                float under[4];
                read_pixel(level.below, cx, cy, under);
                acc[3] *= level.opacity;
                if (level.blend == ImageBlend::Normal && acc[3] >= 1.0f)
                    std::copy_n(acc, 4, under);  // opaque: nothing under it shows
                else if (acc[3] > 0.0f)
                    composite_image_pixel(level.blend, under, acc, under);
                if (!level.above.empty()) {
                    float over[4];
                    read_pixel(level.above, cx, cy, over);
                    if (over[3] > 0.0f) composite_image_pixel(ImageBlend::Normal, under, over, under);
                }
                std::copy_n(under, 4, acc);
            }
            std::uint8_t* p = &out.rgba[(std::size_t(cy) * out.width + cx) * 4];
            p[3] = byte_of(acc[3]);
            for (int k = 0; k < 3; ++k) p[k] = p[3] ? byte_of(acc[k]) : std::uint8_t(0);
        }
}

ImageComposer::~ImageComposer() {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        quit_ = true;
        cancel_ = true;
    }
    wake_.notify_all();
    if (thread_.joinable()) thread_.join();
}

ImageComposed ImageComposer::run(ImagePictureJob& job) {
    const auto t0 = std::chrono::steady_clock::now();
    ImageComposed out;
    out.serial = job.serial;
    out.base = std::move(job.base);
    job.options.pictures = &job.pictures;
    job.options.cancel = &cancel_;
    auto r = composite_image_document(job.doc, job.options);
    if (r.ok()) {
        out.picture = std::move(r->image);
        mark_changes(previous_, out.picture, out.changed);
        previous_ = out.picture;
        if (!r->warnings.empty()) out.warnings = r->warnings.front();
    } else {
        out.error = r.error().message;
    }
    out.milliseconds = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    return out;
}

ImageComposed ImageComposer::run(ImageStackPlan& plan) {
    plan.spent.reset();
    ImageComposed out;
    out.isStack = true;
    out.stackKey = plan.key;
    plan.options.pictures = nullptr;
    plan.options.cancel = &cancel_;
    out.stack = build_image_stack(plan);
    return out;
}

void ImageComposer::start() {
    if (!thread_.joinable()) thread_ = std::thread([this] { loop(); });
}

void ImageComposer::submit(ImagePictureJob job) {
    if (!threaded_ || !job.options.keepProjectRoot) {
        done_.push_back(run(job));
        return;
    }
    {
        std::lock_guard<std::mutex> lock(mutex_);
        pictureJob_ = std::move(job);
    }
    start();
    wake_.notify_all();
}

void ImageComposer::submit(ImageStackPlan plan) {
    if (!threaded_ || !plan.options.keepProjectRoot) {
        done_.push_back(run(plan));
        return;
    }
    {
        std::lock_guard<std::mutex> lock(mutex_);
        stackJob_ = std::move(plan);
    }
    start();
    wake_.notify_all();
}

void ImageComposer::loop() {
    for (;;) {
        std::optional<ImagePictureJob> picture;
        std::optional<ImageStackPlan> stack;
        std::uint64_t generation = 0;
        {
            std::unique_lock<std::mutex> lock(mutex_);
            running_ = runningPicture_ = false;
            wake_.wait(lock, [this] { return quit_ || pictureJob_ || stackJob_; });
            if (quit_) return;
            if (forget_) previous_ = Image{};
            forget_ = false;
            cancel_ = false;
            // the picture first: it is what is looked at
            if (pictureJob_) {
                picture = std::move(pictureJob_);
                pictureJob_.reset();
            } else {
                stack = std::move(stackJob_);
                stackJob_.reset();
            }
            running_ = true;
            runningPicture_ = picture.has_value();
            generation = generation_;
        }
        const AppWakeOnExit wake("image compose");
        if (gate_) gate_(cancel_);
        ImageComposed result = picture ? run(*picture) : run(*stack);
        std::lock_guard<std::mutex> lock(mutex_);
        running_ = runningPicture_ = false;
        if (generation == generation_) done_.push_back(std::move(result));
    }
}

std::optional<ImageComposed> ImageComposer::take() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (done_.empty()) return std::nullopt;
    ImageComposed out = std::move(done_.front());
    done_.erase(done_.begin());
    return out;
}

bool ImageComposer::picture_busy() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return pictureJob_.has_value() || runningPicture_;
}

bool ImageComposer::busy() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return pictureJob_ || stackJob_ || running_ || !done_.empty();
}

void ImageComposer::reset() {
    std::lock_guard<std::mutex> lock(mutex_);
    pictureJob_.reset();
    stackJob_.reset();
    done_.clear();
    ++generation_;
    cancel_ = true;
    if (threaded_)
        forget_ = true;
    else
        previous_ = Image{};
    if (!threaded_) cancel_ = false;
}

}  // namespace fa::editor
