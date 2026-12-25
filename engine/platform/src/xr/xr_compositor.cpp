// fa::xr::Session over an operating system's compositor (xr_compositor.h): the frame calls of the host, the states and
// the poses in the engine's terms. Nothing here is visionOS's own, so the tests run it with a fake host.
#include "xr/xr_compositor.h"

#include <algorithm>
#include <cmath>
#include <mutex>
#include <utility>
#include <vector>

#include "xr/xr_backend.h"

namespace fa::xr::compositor {
namespace {

constexpr i64 kDefaultPeriod = 11'111'111;  // 90 Hz, until two frames say otherwise

struct Registry {
    std::mutex mutex;
    std::shared_ptr<Host> host;
    std::weak_ptr<detail::Backend> live;
};

Registry& registry() {
    static Registry r;
    return r;
}

bool finite(const Mat4& m) {
    return std::all_of(std::begin(m.m), std::end(m.m), [](float v) { return std::isfinite(v); });
}

// The rotation of a rigid transform as a quaternion.
Quat rotation_of(const Mat4& m) {
    const float r00 = m.at(0, 0), r01 = m.at(1, 0), r02 = m.at(2, 0);
    const float r10 = m.at(0, 1), r11 = m.at(1, 1), r12 = m.at(2, 1);
    const float r20 = m.at(0, 2), r21 = m.at(1, 2), r22 = m.at(2, 2);
    const auto twice_root = [](float v) { return 2.0f * std::sqrt(std::max(v, 1e-12f)); };
    if (const float trace = r00 + r11 + r22; trace > 0) {
        const float s = twice_root(trace + 1.0f);
        return normalize(Quat{(r21 - r12) / s, (r02 - r20) / s, (r10 - r01) / s, 0.25f * s});
    }
    if (r00 > r11 && r00 > r22) {
        const float s = twice_root(1.0f + r00 - r11 - r22);
        return normalize(Quat{0.25f * s, (r01 + r10) / s, (r02 + r20) / s, (r21 - r12) / s});
    }
    if (r11 > r22) {
        const float s = twice_root(1.0f + r11 - r00 - r22);
        return normalize(Quat{(r01 + r10) / s, 0.25f * s, (r12 + r21) / s, (r02 - r20) / s});
    }
    const float s = twice_root(1.0f + r22 - r00 - r11);
    return normalize(Quat{(r02 + r20) / s, (r12 + r21) / s, 0.25f * s, (r10 - r01) / s});
}

Pose pose_of(const Mat4& m, Vec3 centre) {
    Pose pose;
    pose.position = Vec3{m.at(3, 0), m.at(3, 1), m.at(3, 2)} - centre;
    pose.orientation = rotation_of(m);
    pose.positionValid = pose.orientationValid = pose.tracked = true;
    return pose;
}

// The angles of a projection of a right-up-back view: x = (P00 * X + P02 * Z) / -Z, and the same for y.
Fov fov_of(const Mat4& p) {
    const float sx = p.at(0, 0), sy = p.at(1, 1), ox = p.at(2, 0), oy = p.at(2, 1);
    Fov fov;
    if (!(sx > 1e-6f) || !(sy > 1e-6f) || !std::isfinite(ox) || !std::isfinite(oy)) {
        fov.left = fov.down = -radians(45.0f);
        fov.right = fov.up = radians(45.0f);
        return fov;
    }
    fov.left = std::atan((ox - 1.0f) / sx);
    fov.right = std::atan((ox + 1.0f) / sx);
    fov.up = std::atan((oy + 1.0f) / sy);
    fov.down = std::atan((oy - 1.0f) / sy);
    return fov;
}

void describe_host(Host& host, Info& info) {
    info.installed = true;
    info.source = "visionos";
    info.runtimeName = "Compositor Services";
    info.headset = true;
    info.system = host.system_name();
    info.orientationTracking = info.positionTracking = true;
    info.spacesKnown = true;
    info.referenceSpaces = {"local", "localFloor"};
    info.blendMode = host.mixed() ? "alphaBlend" : "opaque";
    info.blendModes = {info.blendMode};
}

class CompositorBackend final : public detail::Backend {
public:
    explicit CompositorBackend(std::shared_ptr<Host> host) : host_(std::move(host)) {}
    ~CompositorBackend() override { finish(); }

    Result<void> open(const SessionOptions& options) override {
        if (host_->state() == LayerState::Invalidated) {
            state_ = SessionState::Error;
            error_ = Error{"the immersive space has closed", "open the app again"};
            return error_;
        }
        if (Result<void> r = host_->start_tracking(); !r) {
            state_ = SessionState::Error;
            error_ = r.error();
            return error_;
        }
        origin_ = options.origin;
        open_ = true;
        state_ = SessionState::Waiting;
        changes_ = {SessionState::Waiting};
        return {};
    }

    PollResult poll() override {
        PollResult out;
        out.changes = std::exchange(changes_, {});
        if (!open_) return out;
        const auto change = [&](SessionState next) {
            state_ = next;
            out.changes.push_back(next);
        };
        const LayerState layer = host_->state();
        if (layer == LayerState::Invalidated || stopping_) {
            out.closedByRuntime = !stopping_;
            finish();
            out.changes.push_back(SessionState::Off);
            return out;
        }
        if (layer == LayerState::Running && state_ != SessionState::Focused) {
            change(SessionState::Visible);
            change(SessionState::Focused);
        } else if (layer == LayerState::Paused && state_ == SessionState::Focused) {
            change(SessionState::Visible);
            change(SessionState::Waiting);  // the headset shows nothing of the game
        }
        return out;
    }

    void stop() override {
        if (!open_) return;
        if (!running()) {
            finish();
            return;
        }
        stopping_ = true;
        state_ = SessionState::Stopping;
        changes_.push_back(SessionState::Stopping);
    }

    void close() override { finish(); }

    bool begin_frame(FrameData& data, u64& serial) override {
        if (!open_ || !running() || frameOpen_) return false;
        Timing timing;
        if (!host_->next_frame(timing)) return false;
        const i64 step = timing.presentation - timing_.presentation;
        if (timing_.presentation > 0 && step > 0 && step < 100'000'000) period_ = step;
        timing_ = timing;
        host_->start_update();
        data = {};
        data.displayTime = timing.presentation;
        data.displayPeriod = period_;
        data.posesReadTime = host_->now();
        data.shouldRender = true;
        locate(data, timing.presentation);
        frameOpen_ = true;
        latched_ = drawable_ = false;
        images_ = {};
        serial = ++serial_;
        return true;
    }

    bool latch(u64 serial, FrameData& data) override {
        if (!frameOpen_ || serial != serial_ || latched_) return false;
        latched_ = true;
        host_->end_update();
        host_->wait_until(timing_.optimalInput);
        Drawable drawable;
        if (!host_->start_submission(drawable)) {
            data.shouldRender = false;
            return true;
        }
        drawable_ = true;
        viewCount_ = std::min<u32>(drawable.viewCount, 2);
        views_ = drawable.views;
        width_ = drawable.width;
        height_ = drawable.height;
        data.posesReadTime = host_->now();
        locate(data, drawable.presentation != 0 ? drawable.presentation : timing_.presentation);
        return true;
    }

    bool takes_eye_images() const override { return true; }
    bool blends_by_depth() const override { return host_->mixed(); }

    void submit_eyes(u64 serial, const EyeImages& images) override {
        if (frameOpen_ && serial == serial_) images_ = images;
    }

    Result<void> end_frame(u64 serial) override {
        if (!frameOpen_ || serial != serial_) return {};
        if (!latched_) {  // a frame nothing was drawn in: its drawable is still shown, empty
            FrameData unused;
            (void)latch(serial, unused);
        }
        if (drawable_) host_->present(images_);
        frameOpen_ = drawable_ = false;
        images_ = {};
        return {};
    }

    void haptic(Hand, float, float, float) override {}  // the hands have no motor; a game controller rumbles as a pad
    void stop_haptics(Hand) override {}

    SessionState state() const override { return state_; }
    bool running() const override { return state_ == SessionState::Focused; }
    Error error() const override { return error_; }

    Info info() const override {
        Info info;
        describe_host(*host_, info);
        info.state = state_;
        info.originSpace = origin_ == OriginSpace::Local ? "local" : "localFloor";
        info.floorOrigin = origin_ != OriginSpace::Local;
        info.eyeCount = 2;
        info.eyeWidth = info.maxEyeWidth = width_;
        info.eyeHeight = info.maxEyeHeight = height_;
        info.graphicsApi = "metal";
        info.gpu = host_->gpu_name();
        info.imageFormat = "bgra8Unorm_srgb";
        info.imageWidth = width_;
        info.imageHeight = height_;
        info.refreshRate = static_cast<float>(1.0e9 / static_cast<double>(period_));
        info.inputProblem = "hands and pinches are not read on visionOS by this version: use a game controller";
        return info;
    }

private:
    // The head and the eyes at `time`. The eyes come from the last drawable's views: none before the first one.
    void locate(FrameData& data, i64 time) {
        data.head = {};
        data.eyes = {};
        data.eyeCount = 0;
        const std::optional<Mat4> device = host_->device_anchor(time);
        if (!device || !finite(*device)) return;
        if (origin_ == OriginSpace::Local && !centred_) {
            centre_ = Vec3{device->at(3, 0), device->at(3, 1), device->at(3, 2)};
            centred_ = true;
        }
        data.head = pose_of(*device, centre_);
        if (viewCount_ == 0) return;
        for (u32 i = 0; i < 2; ++i) {
            const View& view = views_[std::min(i, viewCount_ - 1)];
            data.eyes[i].pose = pose_of(*device * view.deviceFromView, centre_);
            data.eyes[i].fov = fov_of(view.projection);
        }
        data.eyeCount = 2;
    }

    void finish() {
        if (!open_) return;
        open_ = false;
        stopping_ = false;
        frameOpen_ = drawable_ = false;
        state_ = SessionState::Off;
        host_->stop_tracking();
    }

    std::shared_ptr<Host> host_;
    OriginSpace origin_ = OriginSpace::Floor;
    SessionState state_ = SessionState::Off;
    Error error_;
    std::vector<SessionState> changes_;
    bool open_ = false, stopping_ = false;

    Timing timing_;
    i64 period_ = kDefaultPeriod;
    u64 serial_ = 0;
    bool frameOpen_ = false, latched_ = false, drawable_ = false, centred_ = false;
    Vec3 centre_{};  // where OriginSpace::Local starts
    std::array<View, 2> views_{};
    u32 viewCount_ = 0, width_ = 0, height_ = 0;
    EyeImages images_;
};

}  // namespace

void set_host(std::shared_ptr<Host> host) {
    std::lock_guard lock(registry().mutex);
    registry().host = std::move(host);
    registry().live.reset();
}

std::shared_ptr<Host> host() {
    std::lock_guard lock(registry().mutex);
    return registry().host;
}

std::shared_ptr<detail::Backend> make_backend(std::shared_ptr<Host> host) {
    auto backend = std::make_shared<CompositorBackend>(std::move(host));
    std::lock_guard lock(registry().mutex);
    registry().live = backend;
    return backend;
}

Info probe(Host& host) {
    std::shared_ptr<detail::Backend> live;
    {
        std::lock_guard lock(registry().mutex);
        live = registry().live.lock();
    }
    if (live && live->state() != SessionState::Off && live->state() != SessionState::Error) return live->info();
    Info info;
    describe_host(host, info);
    return info;
}

}  // namespace fa::xr::compositor
