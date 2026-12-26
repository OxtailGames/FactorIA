// The WebXR provider of fa::xr::Session, all of it but the JavaScript (fa/platform/webxr.h): what the page reports becomes
// session states, FrameData and Info. A page is the browser's script, so every number and string it gives is checked.
#include "fa/platform/webxr.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <mutex>
#include <utility>
#include <vector>

#include "fa/core/log.h"
#include "xr/xr_backend.h"

namespace fa::xr::web {

#if defined(__EMSCRIPTEN__)
std::shared_ptr<Page> browser_page();  // webxr_host_web.cpp
#endif

namespace {

struct Installed {
    std::mutex mutex;
    std::shared_ptr<Page> page;
};
Installed& installed() {
    static Installed value;
    return value;
}

constexpr double kMaxMetres = 1.0e5;
constexpr int kMaxPixels = 16384;
constexpr int kPalm = 0;

double finite_or(double v, double fallback) { return std::isfinite(v) ? v : fallback; }
float unit(double v) { return static_cast<float>(std::clamp(finite_or(v, 0.0), 0.0, 1.0)); }
float signed_unit(double v) { return static_cast<float>(std::clamp(finite_or(v, 0.0), -1.0, 1.0)); }
int whole(double v, int low, int high) {
    return static_cast<int>(
        std::clamp(finite_or(v, static_cast<double>(low)), static_cast<double>(low), static_cast<double>(high)));
}

Pose read_pose(const double* at) {
    Pose pose;
    const int flags = whole(at[0], 0, 3);
    if ((flags & 1) == 0) return pose;
    for (int i = 1; i < 8; ++i)
        if (!std::isfinite(at[i]) || std::fabs(at[i]) > kMaxMetres) return pose;
    const double length = std::sqrt(at[4] * at[4] + at[5] * at[5] + at[6] * at[6] + at[7] * at[7]);
    if (!(length > 1.0e-3)) return pose;
    pose.position = {static_cast<float>(at[1]), static_cast<float>(at[2]), static_cast<float>(at[3])};
    pose.orientation = {static_cast<float>(at[4] / length), static_cast<float>(at[5] / length),
                        static_cast<float>(at[6] / length), static_cast<float>(at[7] / length)};
    pose.positionValid = pose.orientationValid = true;
    pose.tracked = (flags & 2) == 0;
    return pose;
}

// The four angles of a column-major projection matrix: what the browser draws with, in the form the engine takes. A
// matrix that says nothing usable gives a view of 45 degrees on every side.
Fov fov_of(const double* m) {
    constexpr float kQuarter = 0.7853981633974483f;
    Fov fov{-kQuarter, kQuarter, kQuarter, -kQuarter};
    const double sx = m[0], sy = m[5], ox = m[8], oy = m[9];
    if (!std::isfinite(sx) || !std::isfinite(sy) || !std::isfinite(ox) || !std::isfinite(oy)) return fov;
    if (!(sx > 1.0e-6) || !(sy > 1.0e-6)) return fov;
    fov.left = static_cast<float>(std::atan((ox - 1.0) / sx));
    fov.right = static_cast<float>(std::atan((ox + 1.0) / sx));
    fov.up = static_cast<float>(std::atan((oy + 1.0) / sy));
    fov.down = static_cast<float>(std::atan((oy - 1.0) / sy));
    // Numbers so large that the two sides of an angle are one are no projection either.
    if (!(fov.left < fov.right) || !(fov.down < fov.up)) return Fov{-kQuarter, kQuarter, kQuarter, -kQuarter};
    return fov;
}

struct Source {
    int side = -1;  // 0 left, 1 right, -1: by what is free
    RayMode mode = RayMode::TrackedPointer;
    bool hasHand = false;
    ControllerState controls;
    Pose grip, aim;
    HandJoints joints;
};

// The "xr-standard" mapping of the Gamepad API to the engine's control names. Its sticks count down as +y.
ControllerState read_controls(const double* buttons, int buttonCount, const double* axes, int axisCount) {
    ControllerState c;
    const auto value = [&](int i) { return i < buttonCount ? unit(buttons[2 * i]) : 0.0f; };
    const auto flags = [&](int i) { return i < buttonCount ? whole(buttons[2 * i + 1], 0, 3) : 0; };
    const auto button = [&](int i, Button pressed, Button touched) {
        if (flags(i) & 1) c.buttons |= button_bit(pressed);
        if (flags(i) & 3) c.buttons |= button_bit(touched);
    };
    c.trigger = value(0);
    if (flags(0) & 3) c.buttons |= button_bit(Button::TriggerTouch);
    c.grip = value(1);
    button(2, Button::PadClick, Button::PadTouch);
    button(3, Button::StickClick, Button::StickTouch);
    button(4, Button::Primary, Button::PrimaryTouch);
    button(5, Button::Secondary, Button::SecondaryTouch);
    if (flags(6) & 3) c.buttons |= button_bit(Button::ThumbrestTouch);
    const auto axis = [&](int i) { return i < axisCount ? signed_unit(axes[i]) : 0.0f; };
    c.pad = {axis(0), -axis(1)};
    c.stick = {axis(2), -axis(3)};
    return c;
}

// WebXR's 25 joints are ours without the first, the palm, which is made from the middle finger: half way along its
// metacarpal bone, turned as that bone (what OpenXR calls the palm).
HandJoints read_joints(const double* at) {
    HandJoints hand;
    for (std::size_t i = 0; i < kWebJoints; ++i) {
        const double* j = at + i * (kPoseSize + 1);
        const Pose pose = read_pose(j);
        if (!pose.positionValid) return HandJoints{};  // a hand seen in part is a hand not seen
        Joint& out = hand.joints[i + 1];
        out.position = pose.position;
        out.orientation = pose.orientation;
        out.radius = static_cast<float>(std::clamp(finite_or(j[kPoseSize], 0.01), 0.0, 0.1));
    }
    const Joint& metacarpal = hand.joints[11];  // middleMetacarpal
    const Joint& proximal = hand.joints[12];    // middleProximal
    Joint& palm = hand.joints[kPalm];
    palm.position = (metacarpal.position + proximal.position) * 0.5f;
    palm.orientation = metacarpal.orientation;
    palm.radius = (metacarpal.radius + proximal.radius) * 0.5f;
    hand.active = true;
    return hand;
}

Source read_source(const double* at) {
    Source s;
    const int handedness = whole(at[0], 0, 2);
    s.side = handedness - 1;
    s.mode = static_cast<RayMode>(whole(at[1], 0, 3));
    s.hasHand = whole(at[2], 0, 1) == 1;
    const int buttons = whole(at[3], 0, static_cast<int>(kMaxButtons));
    const double* b = at + 4;
    const double* axisAt = b + 2 * kMaxButtons;
    const int axes = whole(axisAt[0], 0, 4);
    s.controls = read_controls(b, buttons, axisAt + 1, axes);
    const double* poses = axisAt + 5;
    s.grip = read_pose(poses);
    s.aim = read_pose(poses + kPoseSize);
    if (s.hasHand) s.joints = read_joints(poses + 2 * kPoseSize);
    return s;
}

// Two hands from the browser's sources. A device that is held or a tracked hand is the hand; a pointer that exists only
// while the player looks and pinches (or touches, or a fixed gaze) is laid over it: its ray is the aim, and it pulls
// the trigger for as long as it lasts (a pointer of its own, with no hand under it, lives just that long).
void read_hands(const double* numbers, int count, std::array<HandState, kHandCount>& hands, bool& handTracking) {
    std::array<Source, kMaxSources> sources;
    for (int i = 0; i < count; ++i)
        sources[static_cast<std::size_t>(i)] =
            read_source(numbers + kSourcesAt + static_cast<std::size_t>(i) * kSourceSize);
    const auto pointer = [](const Source& s) { return s.mode != RayMode::TrackedPointer; };
    for (int i = 0; i < count; ++i) {
        const Source& s = sources[static_cast<std::size_t>(i)];
        if (pointer(s)) continue;
        if (s.hasHand) handTracking = true;
        HandState& hand = hands[static_cast<std::size_t>(s.side < 0 ? 1 : s.side)];
        if (s.hasHand) {
            if (s.joints.active) hand.joints = s.joints;
            if (hand.source == HandSource::Controller || !s.joints.active) continue;
            hand.source = HandSource::Hand;
        } else {
            hand.source = HandSource::Controller;
            hand.controls = s.controls;
        }
        hand.grip.pose = s.grip;
        hand.aim.pose = s.aim;
    }
    std::array<bool, kHandCount> pointed{};
    for (int i = 0; i < count; ++i) {
        const Source& s = sources[static_cast<std::size_t>(i)];
        if (!pointer(s)) continue;
        // One with no side of its own takes the right hand, then the left.
        const std::size_t side = static_cast<std::size_t>(s.side >= 0 ? s.side : (pointed[1] ? 0 : 1));
        if (pointed[side]) continue;
        pointed[side] = true;
        HandState& hand = hands[side];
        const bool down = s.mode == RayMode::TransientPointer || s.controls.trigger > 0.5f;
        if (hand.source == HandSource::None) {
            hand.source = HandSource::Controller;
            hand.grip.pose = s.grip;
        }
        hand.aim.pose = s.aim;
        if (down && hand.source == HandSource::Controller) {
            hand.controls.trigger = 1;
            hand.controls.buttons |= button_bit(Button::TriggerTouch);
        }
    }
}

// ---- the status ----------------------------------------------------------------------------------------------------

enum class Phase : u8 { Idle, Armed, Requesting, Starting, Running, Ending, Ended, Failed, Unsupported };

struct Status {
    bool secure = false, api = false, policy = true;
    std::string vr = "unknown", ar = "unknown";  // "yes", "no", "unknown" (still asking)
    i64 id = 0;
    Phase phase = Phase::Idle;
    std::string visibility = "visible";
    bool closedByBrowser = false;
    bool contextLost = false;
    std::string problem, hint;
    std::string blendMode, space;
    std::string depthUsage;  // "gpu-optimized": the depth never reaches the CPU
    std::vector<std::string> spaces;
    std::vector<std::string> features;  // what the session was given; empty: the browser does not say
    i64 recentred = 0;
    std::array<std::string, kHandCount> profiles;
    int width = 0, height = 0;      // of one eye
    int fbWidth = 0, fbHeight = 0;  // of the layer
    float boundsWidth = 0, boundsDepth = 0;
};

std::string text_of(const Json& j, const char* key, std::size_t limit = 300) {
    const auto it = j.find(key);
    if (it == j.end() || !it->is_string()) return {};
    std::string s = it->get<std::string>();
    if (s.size() > limit) s.resize(limit);
    return s;
}
bool flag_of(const Json& j, const char* key, bool fallback) {
    const auto it = j.find(key);
    return it != j.end() && it->is_boolean() ? it->get<bool>() : fallback;
}
double number_of(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_number() ? finite_or(it->get<double>(), 0.0) : 0.0;
}

Status read_status(const std::string& json) {
    Status s;
    const Json j = parse_json_lenient(json);
    if (!j.is_object()) return s;
    s.secure = flag_of(j, "secure", false);
    s.api = flag_of(j, "api", false);
    s.policy = flag_of(j, "policy", true);
    if (const std::string v = text_of(j, "vr"); !v.empty()) s.vr = v;
    if (const std::string v = text_of(j, "ar"); !v.empty()) s.ar = v;
    s.id = static_cast<i64>(std::clamp(number_of(j, "id"), 0.0, 1.0e15));
    static constexpr std::array<const char*, 9> kPhases{"idle",   "armed", "requesting", "starting",   "running",
                                                        "ending", "ended", "failed",     "unsupported"};
    const std::string phase = text_of(j, "phase");
    for (std::size_t i = 0; i < kPhases.size(); ++i)
        if (phase == kPhases[i]) s.phase = static_cast<Phase>(i);
    if (const std::string v = text_of(j, "visibility"); !v.empty()) s.visibility = v;
    s.closedByBrowser = flag_of(j, "closedByBrowser", false);
    s.contextLost = flag_of(j, "contextLost", false);
    s.problem = text_of(j, "problem");
    s.hint = text_of(j, "hint");
    s.blendMode = text_of(j, "blendMode");
    s.space = text_of(j, "space");
    s.depthUsage = text_of(j, "depthUsage");
    if (const auto it = j.find("spaces"); it != j.end() && it->is_array())
        for (const Json& name : *it)
            if (name.is_string() && s.spaces.size() < 8) s.spaces.push_back(name.get<std::string>());
    if (const auto it = j.find("features"); it != j.end() && it->is_array())
        for (const Json& name : *it)
            if (name.is_string() && s.features.size() < 32) s.features.push_back(name.get<std::string>());
    s.recentred = static_cast<i64>(std::clamp(number_of(j, "recentred"), 0.0, 1.0e9));
    if (const auto it = j.find("profiles"); it != j.end() && it->is_array())
        for (std::size_t h = 0; h < s.profiles.size() && h < it->size(); ++h)
            if ((*it)[h].is_string()) s.profiles[h] = (*it)[h].get<std::string>().substr(0, 120);
    s.width = whole(number_of(j, "width"), 0, kMaxPixels);
    s.height = whole(number_of(j, "height"), 0, kMaxPixels);
    s.fbWidth = whole(number_of(j, "fbWidth"), 0, kMaxPixels);
    s.fbHeight = whole(number_of(j, "fbHeight"), 0, kMaxPixels);
    s.boundsWidth = static_cast<float>(std::clamp(number_of(j, "boundsWidth"), 0.0, 1000.0));
    s.boundsDepth = static_cast<float>(std::clamp(number_of(j, "boundsDepth"), 0.0, 1000.0));
    return s;
}

// Why this page can have no session of `augmented` or not, whatever the player does; nothing when it may.
std::optional<Error> unavailable(const Status& s, bool augmented) {
    if (!s.secure)
        return Error{"the page is not a secure context, so the browser offers it no headset",
                     "serve the game over https, or open it from http://localhost while you develop"};
    if (!s.api)
        return Error{"this browser has no WebXR",
                     "open the game in a browser with WebXR: a headset's own browser, Chrome or Edge"};
    if (!s.policy)
        return Error{"the page may not use the headset: the frame it is in does not allow \"xr-spatial-tracking\"",
                     "give the iframe allow=\"xr-spatial-tracking; fullscreen\" (and the server no Permissions-Policy "
                     "that forbids it)"};
    if ((augmented ? s.ar : s.vr) == "no")
        return Error{std::string("the browser offers no ") + (augmented ? "immersive-ar" : "immersive-vr") +
                         " session on this device",
                     "connect a headset (and start its software) before the page loads, then reload"};
    return std::nullopt;
}

std::string_view camel_blend(const std::string& mode) {
    return mode == "alpha-blend" ? std::string_view("alphaBlend")
           : mode == "additive"  ? std::string_view("additive")
                                 : std::string_view("opaque");
}
std::string camel_space(const std::string& name) {
    if (name == "local-floor") return "localFloor";
    if (name == "bounded-floor") return "stage";
    return name == "viewer" ? "view" : name;
}

Info info_of(const Status& s, bool augmented) {
    Info info;
    info.installed = s.secure && s.api && s.policy;
    info.source = "browser";
    info.runtimeName = "WebXR";
    const bool live = s.phase == Phase::Running || s.phase == Phase::Starting;
    const auto given = [&s](const char* feature) {
        return std::find(s.features.begin(), s.features.end(), feature) != s.features.end();
    };
    info.environmentDepth = live && given("depth-sensing") && s.depthUsage != "gpu-optimized";
    info.environmentDepthWithoutHands = info.environmentDepth;  // read as distances: the engine cuts them out
    info.lightEstimation = live && given("light-estimation");
    info.headset = live || (info.installed && (augmented ? s.ar : s.vr) == "yes");
    if (info.headset) {
        info.system = "the browser's headset";
        info.orientationTracking = info.positionTracking = true;
    }
    if (s.phase == Phase::Running) {
        if (s.width > 0 && s.height > 0) {
            info.eyeCount = 2;
            info.eyeWidth = info.maxEyeWidth = static_cast<u32>(s.width);
            info.eyeHeight = info.maxEyeHeight = static_cast<u32>(s.height);
            info.blendMode = std::string(camel_blend(s.blendMode));
            info.blendModes = {info.blendMode};
            if (info.blendMode != "opaque") info.passthrough = info.blendMode;  // an immersive-ar session
        }
        info.spacesKnown = !s.spaces.empty();
        for (const std::string& name : s.spaces) info.referenceSpaces.push_back(camel_space(name));
        info.originSpace = camel_space(s.space);
        info.floorOrigin = s.space == "local-floor" || s.space == "bounded-floor";
        if (s.boundsWidth > 0 && s.boundsDepth > 0) info.stageBounds = StageBounds{s.boundsWidth, s.boundsDepth};
        info.profiles = s.profiles;
        if (s.fbWidth > 0) {
            info.graphicsApi = "webgl2";
            info.imageFormat = "rgba8";
            info.imageWidth = static_cast<u32>(s.fbWidth);
            info.imageHeight = static_cast<u32>(s.fbHeight);
            info.imageCount = 1;
        }
    }
    if (!s.problem.empty())
        info.problem = Error{s.problem, s.hint};
    else if (std::optional<Error> why = unavailable(s, augmented); why && !live)
        info.problem = std::move(*why);
    else if (!live && (augmented ? s.ar : s.vr) == "unknown")
        info.problem = Error{"the browser has not said yet whether it has a headset", "ask again in a moment"};
    return info;
}

// ---- the session ---------------------------------------------------------------------------------------------------

class WebBackend final : public detail::Backend {
public:
    explicit WebBackend(std::shared_ptr<Page> page) : page_(std::move(page)), numbers_(kFrameSize, 0.0) {}
    ~WebBackend() override { close(); }

    Result<void> open(const SessionOptions& options) override {
        augmented_ = options.page.augmented;
        const Status before = read_status(page_->status());
        if (std::optional<Error> why = unavailable(before, augmented_)) {
            state_ = SessionState::Error;
            error_ = *why;
            return *why;
        }
        static i64 lastId = 0;
        id_ = std::max(lastId, before.id) + 1;
        lastId = id_;
        label_ = options.page.buttonText;
        Json required = Json::array();
        Json optional = Json::array();
        if (options.origin != OriginSpace::Local) optional.push_back("local-floor");
        if (options.origin == OriginSpace::Stage) optional.push_back("bounded-floor");
        if (options.handTracking) optional.push_back("hand-tracking");
        if (options.room) {
            optional.push_back("plane-detection");
            optional.push_back("mesh-detection");
        }
        if (options.anchors) optional.push_back("anchors");
        // Both are about the real world a see-through session shows; a browser that has neither leaves them out.
        if (augmented_ && options.depth) optional.push_back("depth-sensing");
        if (augmented_ && options.light) optional.push_back("light-estimation");
        depthWanted_ = lightWanted_ = false;
        keepsAnchors_ = options.anchors;
        asksRoom_ = options.room;
        asks_.clear();
        anchors_.reset();
        room_.reset();
        const Json request = Json::object(
            {{"id", id_},
             {"mode", augmented_ ? "immersive-ar" : "immersive-vr"},
             {"required", std::move(required)},
             {"optional", std::move(optional)},
             {"scale", std::clamp(static_cast<double>(finite_or(options.page.framebufferScale, 1.0)), 0.25, 2.0)},
             {"foveation", std::clamp(static_cast<double>(finite_or(options.page.foveation, -1.0)), -1.0, 1.0)},
             {"button", Json::object({{"text", options.page.buttonText},
                                      {"color", options.page.buttonColor},
                                      {"background", options.page.buttonBackground},
                                      {"centre", options.page.buttonCentre}})},
             {"wait", options.page.buttonOnly}});
        page_->request(request.dump(-1, ' ', false, Json::error_handler_t::replace));
        open_ = true;
        state_ = SessionState::Off;
        recentred_ = 0;
        seenFrame_ = false;
        status_ = read_status(page_->status());
        return {};
    }

    PollResult poll() override {
        PollResult out;
        if (!open_) return out;
        status_ = read_status(page_->status());
        if (status_.id != id_) return out;
        const auto change = [&](SessionState next) {
            if (state_ == next) return;
            state_ = next;
            out.changes.push_back(next);
        };
        if (status_.recentred > recentred_) {
            recentred_ = status_.recentred;
            out.recentred = true;
        }
        if (status_.problem != saidProblem_) {
            saidProblem_ = status_.problem;
            if (!saidProblem_.empty()) FA_WARN("xr", "{} ({})", status_.problem, status_.hint);
        }
        if (status_.contextLost && (status_.phase == Phase::Running || status_.phase == Phase::Starting)) {
            error_ = Error{status_.problem.empty() ? "the browser lost the graphics context" : status_.problem,
                           status_.hint.empty() ? "reload the page" : status_.hint};
            page_->end();
            open_ = false;
            change(SessionState::Lost);
            return out;
        }
        switch (status_.phase) {
            case Phase::Armed:
            case Phase::Requesting: break;
            case Phase::Starting: change(SessionState::Waiting); break;
            case Phase::Running:
                change(!seenFrame_ || status_.visibility == "hidden" ? SessionState::Waiting
                       : status_.visibility == "visible-blurred"     ? SessionState::Visible
                                                                     : SessionState::Focused);
                break;
            case Phase::Ending: change(SessionState::Stopping); break;
            case Phase::Failed:
                error_ = Error{status_.problem, status_.hint};
                open_ = false;
                change(SessionState::Error);
                break;
            case Phase::Idle:
            case Phase::Unsupported:
            case Phase::Ended:
                out.closedByRuntime = status_.closedByBrowser && !stopping_ && state_ != SessionState::Off;
                open_ = false;
                change(SessionState::Off);
                break;
        }
        return out;
    }

    void stop() override {
        if (!open_) return;
        stopping_ = true;
        page_->end();
        status_ = read_status(page_->status());
        if (state_ == SessionState::Off) open_ = false;  // it was only waiting for the click
    }

    void close() override {
        if (open_) page_->end();
        open_ = false;
        state_ = SessionState::Off;
    }

    bool begin_frame(FrameData& data, u64& serial) override {
        if (!open_ || !running()) return false;
        const std::size_t written = page_->frame(numbers_.data(), numbers_.size());
        bool hands = false;
        if (!decode_frame(numbers_.data(), written, data, hands)) return false;
        handTracking_ = handTracking_ || hands;
        seenFrame_ = true;
        serial = ++serial_;
        if (depthWanted_) read_depth(data);
        if (lightWanted_) read_light(data.light);
        if (roomWanted_) read_room(page_->room());
        if (keepsAnchors_) read_anchors(page_->anchors(asks_json()));
        return true;
    }

    Result<void> end_frame(u64) override { return {}; }  // the browser shows the frame when its callback returns

    // The last room is kept while nobody wants it: the page sends it again only when it changes.
    void set_room_wanted(bool on) override { roomWanted_ = on; }
    void set_depth_wanted(bool on, bool) override { depthWanted_ = on; }  // the hands are cut out of the picture later
    void set_light_wanted(bool on) override { lightWanted_ = on; }
    real_room::RoomPtr room() const override { return roomWanted_ && open_ && running() ? room_ : nullptr; }

    // A browser asks as the session starts, and gives no feature it lacks or the player refused.
    Access access(Need need) override {
        if (!open_ || !(need == Need::Room ? asksRoom_ : keepsAnchors_)) return Access::Unavailable;
        if (!running()) return Access::Asking;
        const auto has = [this](const char* feature) {
            return std::find(status_.features.begin(), status_.features.end(), feature) != status_.features.end();
        };
        const bool given = status_.features.empty() ||
                           (need == Need::Room ? has("plane-detection") || has("mesh-detection") : has("anchors"));
        return given ? Access::Granted : Access::Unavailable;
    }

    // Kept until the next frame: a browser makes an anchor only inside one.
    bool anchor_request(const anchors::Request& request) override {
        constexpr std::size_t kMaxAsks = 256;
        if (!open_ || !keepsAnchors_ || asks_.size() >= kMaxAsks) return false;
        asks_.push_back(request);
        return true;
    }
    anchors::SetPtr anchors() const override { return open_ && running() ? anchors_ : nullptr; }

    void haptic(Hand hand, float amplitude, float seconds, float) override {
        if (!open_ || state_ != SessionState::Focused || !(amplitude > 0)) return;
        const double ms = seconds > 0 ? std::min(static_cast<double>(seconds) * 1000.0, 10000.0) : 5.0;
        page_->haptic(static_cast<int>(hand), std::min(static_cast<double>(amplitude), 1.0), ms);
    }

    void stop_haptics(Hand hand) override {
        if (open_) page_->haptic(static_cast<int>(hand), 0.0, 0.0);
    }

    SessionState state() const override { return state_; }
    bool running() const override {
        return state_ == SessionState::Waiting || state_ == SessionState::Visible || state_ == SessionState::Focused;
    }
    Error error() const override { return error_; }

    bool pending() const override {
        return open_ && state_ == SessionState::Off && !stopping_ &&
               (status_.id != id_ || status_.phase == Phase::Armed || status_.phase == Phase::Requesting);
    }

    // Read now, not at the last poll(): the click may have come since.
    bool asking() const override {
        if (!pending()) return false;
        const Status now = read_status(page_->status());
        return now.id == id_ && now.phase == Phase::Requesting;
    }

    void relabel(const std::string& text) override {
        if (text == label_ || !pending()) return;
        label_ = text;
        page_->relabel(text);
    }

    Info info() const override {
        Info info = info_of(status_, augmented_);
        info.state = state_;
        info.handTracking = handTracking_;
        if (pending() && !info.problem)
            info.problem = Error{"waiting for the player to click the \"" + label_ + "\" button",
                                 "a browser starts a headset session only after a click"};
        return info;
    }

private:
    std::shared_ptr<Page> page_;
    std::vector<double> numbers_;
    bool roomWanted_ = false;
    real_room::RoomPtr room_;
    bool keepsAnchors_ = false;
    bool asksRoom_ = false;
    std::vector<anchors::Request> asks_;
    anchors::SetPtr anchors_;

    bool depthWanted_ = false, lightWanted_ = false;
    std::vector<float> depth_;
    u64 depthSerial_ = 0;

    // The page's picture was measured from the views of the same frame.
    void read_depth(FrameData& data) {
        if (data.eyeCount != 2) return;
        depth_.resize(kDepthSize);
        const std::size_t written = page_->depth(depth_.data(), depth_.size());
        if (written < 2 || written > depth_.size()) return;
        const int width = whole(depth_[0], 0, kDepthSide), height = whole(depth_[1], 0, kDepthSide);
        const std::size_t count = 2 * static_cast<std::size_t>(width) * static_cast<std::size_t>(height);
        if (count == 0 || written < 2 + count) return;
        auto picture = std::make_shared<real_depth::Picture>();
        picture->width = width;
        picture->height = height;
        picture->meters.assign(depth_.begin() + 2, depth_.begin() + 2 + static_cast<std::ptrdiff_t>(count));
        picture->serial = ++depthSerial_;
        data.depth.picture = std::move(picture);
        for (std::size_t i = 0; i < 2; ++i) {
            const Fov& fov = data.eyes[i].fov;
            data.depth.views[i] = {data.eyes[i].pose, fov.left, fov.right, fov.up, fov.down};
        }
    }

    void read_light(real_light::Estimate& out) {
        double n[kLightSize]{};
        if (page_->light(n, kLightSize) != kLightSize) return;
        const auto number = [&n](std::size_t i) { return static_cast<float>(finite_or(n[i], 0.0)); };
        out.valid = true;
        out.ambient = real_light::clamped({number(0) * real_light::kShAverage, number(1) * real_light::kShAverage,
                                           number(2) * real_light::kShAverage});
        const Vec3 to{number(3), number(4), number(5)};
        const Quat space{number(9), number(10), number(11), number(12)};
        const Vec3 color = real_light::clamped({number(6), number(7), number(8)});
        const float size = length(to);
        if (size > 0.5f && size < 2.0f && (color.x > 0 || color.y > 0 || color.z > 0)) {
            const float turn = std::sqrt(space.x * space.x + space.y * space.y + space.z * space.z + space.w * space.w);
            out.toMain = normalize(turn > 0.5f && turn < 2.0f ? normalize(space).rotate(to) : to);
            out.mainColor = color;
            out.hasMain = true;
        }
    }

    std::string asks_json() {
        if (asks_.empty()) return "";
        static constexpr const char* kDo[] = {"create", "load", "save", "remove"};
        Json out = Json::array();
        for (const anchors::Request& r : asks_) {
            const Quat q = r.orientation;
            out.push_back(Json::object({{"do", kDo[static_cast<std::size_t>(r.kind)]},
                                        {"name", r.name},
                                        {"position", Json::array({r.position.x, r.position.y, r.position.z})},
                                        {"rotation", Json::array({q.x, q.y, q.z, q.w})},
                                        {"id", r.id}}));
        }
        asks_.clear();
        return out.dump(-1, ' ', false, Json::error_handler_t::replace);
    }

    // What the page says of the anchors. A list that is wrong anywhere is left as the last good one.
    void read_anchors(const std::string& text) {
        constexpr std::size_t kMaxText = 256u * 1024u;
        if (text.empty() || text.size() > kMaxText) return;
        const Json said = Json::parse(text, nullptr, false);
        if (!said.is_object()) return;
        if (!said.contains("anchors")) return;
        const Result<anchors::SetPtr> read = anchors::from_json(said, "");
        if (read.ok()) anchors_ = read.value();
    }

    // What the page says of the room. Each piece is checked on its own: one that is wrong does not lose the others.
    void read_room(const std::string& text) {
        constexpr std::size_t kMaxText = 32u * 1024u * 1024u;
        if (text.empty() || text.size() > kMaxText) return;
        const Json said = Json::parse(text, nullptr, false);
        if (!said.is_object()) return;
        const auto list = said.find("pieces");
        if (list == said.end() || !list->is_array()) return;
        std::vector<real_room::Piece> pieces;
        for (std::size_t i = 0; i < list->size() && pieces.size() < real_room::kMaxPieces; ++i) {
            Result<std::vector<real_room::Piece>> one =
                real_room::pieces_from_json(Json::array({(*list)[i]}), "/pieces");
            if (one.ok() && !one.value().empty()) pieces.push_back(std::move(one.value().front()));
        }
        room_ = real_room::update(room_, std::move(pieces));
    }
    Status status_;
    SessionState state_ = SessionState::Off;
    Error error_;
    std::string label_;
    std::string saidProblem_;
    i64 id_ = 0;
    i64 recentred_ = 0;
    u64 serial_ = 0;
    bool open_ = false;
    bool stopping_ = false;
    bool augmented_ = false;
    bool seenFrame_ = false;
    bool handTracking_ = false;
};

}  // namespace

#if !defined(__EMSCRIPTEN__) || defined(FA_WEB_XR)
std::shared_ptr<Page> page() {
    {
        std::lock_guard lock(installed().mutex);
        if (installed().page) return installed().page;
    }
#if defined(__EMSCRIPTEN__)
    return browser_page();
#else
    return nullptr;
#endif
}
#endif

void set_page(std::shared_ptr<Page> replacement) {
    std::lock_guard lock(installed().mutex);
    installed().page = std::move(replacement);
}

Info probe(Page& from) {
    const Status s = read_status(from.status());
    Info info = info_of(s, false);
    info.state = s.phase == Phase::Running || s.phase == Phase::Starting ? SessionState::Waiting : SessionState::Off;
    return info;
}

bool decode_frame(const double* numbers, std::size_t count, FrameData& out, bool& handTracking) {
    if (!numbers || count < kFrameSize || numbers[0] != kFrameVersion) return false;
    out = FrameData{};
    out.displayTime = static_cast<i64>(std::clamp(finite_or(numbers[1], 0.0), 0.0, 1.0e12) * 1.0e6);
    if (const double rate = finite_or(numbers[2], 0.0); rate > 1.0 && rate < 1000.0)
        out.displayPeriod = static_cast<i64>(1.0e9 / rate);
    PageLayer& layer = out.layer;
    layer.framebuffer = static_cast<u32>(whole(numbers[3], 0, 1 << 30));
    layer.width = whole(numbers[4], 0, kMaxPixels);
    layer.height = whole(numbers[5], 0, kMaxPixels);
    const int views = whole(numbers[6], 0, 2);
    const int sources = whole(numbers[7], 0, static_cast<int>(kMaxSources));
    out.head = read_pose(numbers + kHeadAt);
    bool located = views > 0;
    for (int i = 0; i < 2; ++i) {
        // A page with one view (a handheld device) has both eyes in it.
        const double* view =
            numbers + kViewsAt + static_cast<std::size_t>(std::min(i, std::max(views - 1, 0))) * kViewSize;
        Eye& eye = out.eyes[static_cast<std::size_t>(i)];
        eye.pose = read_pose(view);
        eye.fov = fov_of(view + kPoseSize);
        located = located && eye.pose.positionValid;
        const double* r = view + kPoseSize + 16;
        LayerViewport& viewport = layer.eyes[static_cast<std::size_t>(i)];
        viewport.x = whole(r[0], 0, layer.width);
        viewport.y = whole(r[1], 0, layer.height);
        viewport.width = whole(r[2], 0, layer.width - viewport.x);
        viewport.height = whole(r[3], 0, layer.height - viewport.y);
    }
    out.eyeCount = located ? 2 : 0;
    out.shouldRender = located && layer.framebuffer != 0;
    read_hands(numbers, sources, out.hands, handTracking);
    return true;
}

}  // namespace fa::xr::web

namespace fa::xr::detail {

std::shared_ptr<Backend> make_web_backend(std::shared_ptr<web::Page> page) {
    return std::make_shared<web::WebBackend>(std::move(page));
}

}  // namespace fa::xr::detail
