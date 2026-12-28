#include "vector_picture.h"

#include <chrono>
#include <utility>

#include "fa/platform/app.h"

namespace fa::editor {

VectorRenderer::~VectorRenderer() {
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        quit_ = true;
        waiting_.reset();
    }
    wake_.notify_all();
    if (thread_.joinable()) thread_.join();
}

VectorPictureDone VectorRenderer::run(const VectorPictureJob& job) {
    VectorPictureDone out;
    out.region = job.region;
    out.revision = job.revision;
    out.zoom = job.zoom;
    if (!job.svg) return out;
    const auto t0 = std::chrono::steady_clock::now();
    Result<Image> image = vector_rasterize(*job.svg, &job.region, job.width, job.height, nullptr, job.limits);
    out.ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    if (image.ok())
        out.image = std::move(*image);
    else
        out.error = image.error().message;
    return out;
}

void VectorRenderer::request(VectorPictureJob job) {
    if (!threaded_) {
        ++started_;
        done_ = run(job);
        return;
    }
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        waiting_ = std::move(job);
        if (!thread_.joinable()) thread_ = std::thread([this] { work(); });
    }
    wake_.notify_all();
}

void VectorRenderer::work() {
    for (;;) {
        VectorPictureJob job;
        std::uint64_t generation = 0;
        {
            std::unique_lock<std::mutex> lock(mutex_);
            running_ = false;
            if (!waiting_) idle_.notify_all();
            wake_.wait(lock, [this] { return quit_ || waiting_.has_value(); });
            if (quit_) return;
            job = std::move(*waiting_);
            waiting_.reset();
            running_ = true;
            generation = generation_;
            ++started_;
        }
        const AppWakeOnExit wake("vector picture");
        VectorPictureDone done = run(job);
        const std::lock_guard<std::mutex> lock(mutex_);
        running_ = false;
        if (generation == generation_) done_ = std::move(done);
        if (!waiting_) idle_.notify_all();
    }
}

std::optional<VectorPictureDone> VectorRenderer::take() {
    const std::lock_guard<std::mutex> lock(mutex_);
    std::optional<VectorPictureDone> out = std::move(done_);
    done_.reset();
    return out;
}

bool VectorRenderer::busy() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return waiting_.has_value() || running_ || done_.has_value();
}

void VectorRenderer::reset() {
    const std::lock_guard<std::mutex> lock(mutex_);
    waiting_.reset();
    done_.reset();
    ++generation_;
}

void VectorRenderer::finish() {
    if (!threaded_) return;
    std::unique_lock<std::mutex> lock(mutex_);
    idle_.wait(lock, [this] { return !running_ && !waiting_; });
}

std::uint64_t VectorRenderer::started() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return started_;
}

}  // namespace fa::editor
