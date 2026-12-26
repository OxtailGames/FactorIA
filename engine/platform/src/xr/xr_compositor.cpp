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
constexpr std::size_t kMaxAnchorAsks = 256;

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

Pose pose_of(const Mat4& m, Vec3 centre) {
    Pose pose;
    pose.position = Vec3{m.at(3, 0), m.at(3, 1), m.at(3, 2)} - centre;
    pose.orientation = vision::rotation_of(m);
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
    info.hover = false;  // the system tells no gaze: a ray comes with a pinch
    info.referenceSpaces = {"local", "localFloor"};
    info.blendMode = host.mixed() ? "alphaBlend" : "opaque";
    info.blendModes = {info.blendMode};
    if (host.mixed()) info.passthrough = info.blendMode;  // the room shows where the game's picture is transparent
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
        roomAllowed_ = options.room;
        anchorsAllowed_ = options.anchors;
        lightAllowed_ = options.light;
        forget_input();
        if (options.handTracking) host_->start(Sense::Hands);
        host_->start(Sense::Controllers);  // nothing until one is connected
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
            // A pinch does not outlive the picture it was made on: the hand is seen to let go when the game goes on.
            (void)host_->take_pinches();
            hands_.let_go();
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
        sense(data, timing.trackable > 0 ? timing.trackable : timing.presentation);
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
        images_.covered = seeThrough_;
        if (drawable_) host_->present(images_);
        frameOpen_ = drawable_ = false;
        images_ = {};
        return {};
    }

    void haptic(Hand hand, float amplitude, float seconds, float frequency) override {
        host_->haptic(hand, amplitude, seconds, frequency);  // spatial controllers; the hands have no motor
    }
    void stop_haptics(Hand hand) override { host_->stop_haptics(hand); }

    // In a mixed space the room shows through the picture's coverage, so it is read only while the game sees through.
    void set_passthrough(bool on) override { seeThrough_ = on && host_->mixed(); }
    void set_room_wanted(bool on) override {
        roomWanted_ = on;
        if (on && open_ && roomAllowed_) host_->start(Sense::Room);
    }
    real_room::RoomPtr room() const override {
        return roomWanted_ && roomAllowed_ && open_ ? host_->room(centre_) : nullptr;
    }
    void set_light_wanted(bool on) override {
        lightWanted_ = on;
        if (on && open_ && lightAllowed_) host_->start(Sense::Light);
    }
    // What the project does not use ("xr": {"room", "anchors"}) is not there, as on any other headset.
    Access access(Need need) override {
        if (!(need == Need::Room ? roomAllowed_ : anchorsAllowed_)) return Access::Unavailable;
        return host_->access(need == Need::Room ? Sense::Room : Sense::Anchors);
    }
    bool anchor_request(const anchors::Request& request) override {
        if (!open_ || !host_->anchor_platform() || access(Need::Anchors) == Access::Unavailable) return false;
        // A removal is not refused as early: the headset would keep what the game takes for removed.
        const bool removal = request.kind == anchors::Request::Kind::Remove;
        if (anchorAsks_.size() >= (removal ? 4 : 1) * kMaxAnchorAsks) {
            anchors_.deny(request, "too many anchor requests are waiting for the headset to find where it is");
            return true;
        }
        host_->start(Sense::Anchors);
        anchorAsks_.push_back(request);
        return true;
    }
    anchors::SetPtr anchors() const override { return anchors_.set(); }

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
        const Access hands = host_->access(Sense::Hands);
        info.handTracking = hands == Access::Granted;
        if (hands == Access::Refused)
            info.inputProblem =
                "the player did not allow hand tracking: the hands' joints are not read (look and pinch still works)";
        info.lightEstimation = lightAllowed_ && host_->access(Sense::Light) != Access::Unavailable;
        return info;
    }

private:
    // The hands, pinches, light and anchors of one frame.
    void sense(FrameData& data, i64 time) {
        std::array<vision::RawHand, 2> raw{};
        std::array<vision::RawController, 2> held{};
        host_->sample(time, raw, held);
        hands_.push(host_->take_pinches());
        data.hands = hands_.frame(raw, held, data.head, centre_);
        data.light = lightWanted_ && lightAllowed_ ? host_->light() : real_light::Estimate{};

        vision::AnchorPlatform* platform = host_->anchor_platform();
        if (!platform) return;
        const Access allowed = host_->access(Sense::Anchors);
        const bool answered = allowed != Access::Asking && allowed != Access::NotAsked;
        if (answered && (allowed != Access::Granted || host_->anchors_ready()))
            for (const anchors::Request& r : std::exchange(anchorAsks_, {})) {
                if (allowed == Access::Granted)
                    anchors_.apply(r, *platform, centre_);
                else
                    anchors_.deny(r, "the player did not allow anchors (game.xr.permission(\"anchors\"))");
            }
        for (const vision::AnchorEvent& e : host_->take_anchor_events()) anchors_.event(e, *platform, centre_);
        anchors_.tick(time);
    }

    void forget_input() {
        (void)host_->take_pinches();
        hands_.reset();
    }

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
        forget_input();
        if (vision::AnchorPlatform* platform = host_->anchor_platform()) anchors_.end(*platform);
        anchorAsks_.clear();
        roomWanted_ = lightWanted_ = seeThrough_ = false;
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
    vision::Hands hands_;
    vision::Anchors anchors_;
    std::vector<anchors::Request> anchorAsks_;  // until the player has answered and the world is tracked
    bool roomWanted_ = false, lightWanted_ = false;
    bool roomAllowed_ = false, anchorsAllowed_ = false, lightAllowed_ = false;  // the project's settings
    bool seeThrough_ = false;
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
