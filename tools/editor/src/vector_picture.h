// The picture of the Vector panel, drawn by the engine's rasterizer on a thread of its own: a drawing of thousands of
// paths takes longer to rasterize than a frame may take. One job waits at most (a newer one replaces it), the result
// wakes the editor, and a result for a document that was closed is thrown away.
#pragma once

#include <condition_variable>
#include <cstdint>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <thread>

#include "fa/core/import_limits.h"
#include "fa/tooling/vector_edit.h"

namespace fa::editor {

struct VectorPictureJob {
    std::shared_ptr<const std::string> svg;
    ImportLimits limits;
    VecRect region;  // of the drawing space
    int width = 0, height = 0;
    std::uint64_t revision = 0;  // of the drawing (VectorModel::revision)
    double zoom = 0;             // the zoom it was asked for at
};

struct VectorPictureDone {
    VecRect region;
    std::uint64_t revision = 0;
    double zoom = 0;
    double ms = 0;      // the rasterizer's time
    std::string error;  // why there is no image
    Image image;
};

class VectorRenderer {
public:
    // Not threaded: request() draws before it returns.
    explicit VectorRenderer(bool threaded = true) : threaded_(threaded) {}
    ~VectorRenderer();
    VectorRenderer(const VectorRenderer&) = delete;
    VectorRenderer& operator=(const VectorRenderer&) = delete;

    void request(VectorPictureJob job);
    std::optional<VectorPictureDone> take();
    // A job is waiting or running, or its result was not taken yet.
    bool busy() const;
    // Forgets the job that waits and the results; what runs now is thrown away when it ends.
    void reset();
    // Blocks until nothing waits or runs (tests and the measures).
    void finish();
    std::uint64_t started() const;  // jobs the rasterizer began

private:
    static VectorPictureDone run(const VectorPictureJob& job);
    void work();

    const bool threaded_;
    mutable std::mutex mutex_;
    std::condition_variable wake_, idle_;
    std::optional<VectorPictureJob> waiting_;
    std::optional<VectorPictureDone> done_;
    bool running_ = false, quit_ = false;
    std::uint64_t generation_ = 0, started_ = 0;
    std::thread thread_;
};

}  // namespace fa::editor
