// See modeler_before_after.h.
#include "modeler_before_after.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <exception>
#include <future>

#include "fa/core/fs.h"
#include "fa/platform/app.h"

namespace fa::editor {

ModelerCompareLayout modeler_compare_layout(float availW, float availH, float gap, int minSize, int maxSize) {
    const float sideW = (availW - gap) * 0.5f, sideH = availH;    // side by side
    const float stackW = availW, stackH = (availH - gap) * 0.5f;  // one above the other
    ModelerCompareLayout out;
    out.stacked = std::min(stackW, stackH) > std::min(sideW, sideH);
    const float w = out.stacked ? stackW : sideW, h = out.stacked ? stackH : sideH;
    out.width = std::clamp(int(w), minSize, maxSize);
    out.height = std::clamp(int(h), minSize, maxSize);
    return out;
}

ModelerCompare::ModelerCompare(std::string projectDir) : projectDir_(std::move(projectDir)) {}

ModelerCompare::~ModelerCompare() {
    if (running_.future.valid()) running_.future.wait();  // a load is bounded (2,000,000 triangles a side)
}

ModelerCompare::Loaded ModelerCompare::load(const std::string& projectDir, const std::string& before,
                                            const std::string& after, bool projectRootHeld) {
    Loaded out;
    try {
        auto loaded = load_compare_sides(projectDir, before, after, projectRootHeld);
        if (!loaded.ok()) {
            out.error = loaded.error().message;
            if (!loaded.error().hint.empty()) out.error += " " + loaded.error().hint;
            return out;
        }
        auto sides = std::make_shared<ModelCompareSides>(std::move(*loaded));
        out.numbers = model_compare_numbers(*sides);
        ModelViewItem a, b;
        a.mesh = &sides->before.mesh;
        b.mesh = &sides->after.mesh;
        out.frame = frame_model_items({a, b});  // the sphere around the union of both bounds
        out.sides = std::move(sides);
    } catch (const std::exception& e) {
        // An exception out of a worker would come back from future::get() on the UI thread: it becomes the window's error.
        out = Loaded{};
        out.error = std::string("The models could not be read: ") + e.what();
    }
    return out;
}

void ModelerCompare::apply(Loaded&& loaded) {
    ++rev_;
    if (loaded.sides) {
        sides_ = std::move(loaded.sides);
        numbers_ = std::move(loaded.numbers);
        frame_ = loaded.frame;
        error_.clear();
        state_ = State::Ready;
    } else {
        sides_.reset();
        numbers_ = Json();
        error_ = std::move(loaded.error);
        state_ = State::Failed;
    }
}

void ModelerCompare::start() {
    const std::string dir = projectDir_, before = before_, after = after_;
    running_.request = request_;
    // Decided here, on the UI thread: a worker may only read the VFS's project when it already is this window's project (a document
    // reads its fonts and pictures through it). Otherwise the load runs right here, which sets the root for the call and restores it.
    const bool held = fs::project_root() == fs::path_from_utf8(dir);
    if (!async_ || !held) {
        std::promise<Loaded> done;
        done.set_value(load(dir, before, after, false));
        running_.future = done.get_future();
    } else {
        running_.future =
            std::async(std::launch::async, [dir, before, after] {
            const AppWakeOnExit wake("model compare");
            return load(dir, before, after, true);
        });
    }
}

void ModelerCompare::collect() {
    if (running_.future.valid() && running_.future.wait_for(std::chrono::seconds(0)) == std::future_status::ready) {
        Loaded loaded = running_.future.get();
        if (running_.request == request_) apply(std::move(loaded));  // an older request's result is dropped
    }
    if (state_ == State::Loading && !running_.future.valid()) {
        start();
        collect();  // an inline load (no worker, or a project that is not the VFS's) is ready already
    }
}

void ModelerCompare::open(const std::string& before, const std::string& after) {
    ++request_;
    ++rev_;
    before_ = before;
    after_ = after;
    sides_.reset();
    numbers_ = Json();
    error_.clear();
    state_ = State::Loading;
    if (!running_.future.valid()) {
        start();
        collect();  // an inline load (no worker, or a project that is not the VFS's) is ready already
    }
}

void ModelerCompare::close() {
    ++request_;
    ++rev_;
    before_.clear();
    after_.clear();
    sides_.reset();
    numbers_ = Json();
    error_.clear();
    state_ = State::Empty;
}

void ModelerCompare::tick() { collect(); }

void ModelerCompare::settle() {
    for (int i = 0; i < 8 && state_ == State::Loading; ++i) {
        if (running_.future.valid()) running_.future.wait();
        collect();
    }
}

bool ModelerCompare::set_mode(ModelViewMode mode) {
    if (mode == mode_) return false;
    mode_ = mode;
    ++rev_;
    return true;
}

void ModelerCompare::orbit(float dx, float dy) {
    if (dx == 0.0f && dy == 0.0f) return;
    yaw_ -= dx * 0.5f;
    pitch_ = std::clamp(pitch_ + dy * 0.5f, -89.0f, 89.0f);
    if (yaw_ > 180.0f) yaw_ -= 360.0f;
    if (yaw_ < -180.0f) yaw_ += 360.0f;
    ++rev_;
}

void ModelerCompare::zoom_by(float steps) {
    const float z = std::clamp(zoom_ * std::pow(1.1f, steps), 0.2f, 8.0f);
    if (z == zoom_) return;
    zoom_ = z;
    ++rev_;
}

void ModelerCompare::set_orthographic(bool on) {
    if (on == ortho_) return;
    ortho_ = on;
    ++rev_;
}

void ModelerCompare::reset_view() {
    if (yaw_ == 30.0f && pitch_ == 20.0f && zoom_ == 1.0f) return;
    yaw_ = 30.0f;
    pitch_ = 20.0f;
    zoom_ = 1.0f;
    ++rev_;
}

ModelViewOptions ModelerCompare::options(int w, int h, int supersample) const {
    ModelViewOptions o;
    o.mode = mode_;
    o.width = w;
    o.height = h;
    o.yawDeg = double(yaw_);
    o.pitchDeg = double(pitch_);
    o.zoom = double(zoom_);
    o.orthographic = ortho_;
    o.supersample = supersample;
    o.center = frame_.center;  // the union of both bounds, for both pictures
    o.radius = frame_.radius;
    return o;
}

ModelViewCamera ModelerCompare::camera(int w, int h) const {
    return model_view_camera(options(w, h), frame_.center, frame_.radius);
}

Image ModelerCompare::render(Side side, int w, int h, int supersample) const {
    if (!sides_) return {};
    const ModelCompareSide& s = side == Side::Before ? sides_->before : sides_->after;
    ModelViewItem item;
    item.mesh = &s.mesh;
    ModelViewOptions o = options(w, h, supersample);
    o.textureSizes = s.textureSizes;
    return render_model_view({item}, o);
}

}  // namespace fa::editor
