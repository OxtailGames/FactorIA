#include "xr_play.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "fa/core/command.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/platform/input.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"

namespace fa {

namespace {

constexpr float kStandingHeight = 1.7f;  // metres: the simulated head over a floor
constexpr float kWalkSpeed = 1.5f;       // metres per second, the simulated player's keys
constexpr float kLookSpeed = 0.2f;       // degrees per pixel of the mouse
constexpr float kFar = 1000.0f;          // metres a simulated pose may be from the origin
constexpr std::size_t kMaxPathKeys = 1000;
constexpr int kStopFrames = 600;  // a runtime that never answers a request to stop is closed after these frames

double rounded(float value) { return std::round(static_cast<double>(value) * 1000.0) / 1000.0; }

Json vec_json(const Vec3& v) { return Json::array({rounded(v.x), rounded(v.y), rounded(v.z)}); }

[[noreturn]] void refuse(const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", "xr.simulate: " + message, hint);
}

// A number within [low, high], or refused (NaN and infinities are outside every range).
float number(const Json& value, const std::string& where, double low, double high) {
    const double v = value.is_number() ? value.get<double>() : 0.0;
    if (!value.is_number() || !(v >= low && v <= high))
        refuse("'" + where + "' must be a number from " + Json(low).dump() + " to " + Json(high).dump() + ", got " +
                   value.dump().substr(0, 40),
               "Example: xr.simulate {\"position\": [0, 1.7, 0], \"rotation\": [0, 90, 0]}");
    return static_cast<float>(v);
}

Vec3 vector(const Json& value, const std::string& where, double limit) {
    if (!value.is_array() || value.size() != 3)
        refuse("'" + where + "' must be [x, y, z], got " + value.dump().substr(0, 40), "Example: [0, 1.7, -2]");
    return {number(value[0], where + "[0]", -limit, limit), number(value[1], where + "[1]", -limit, limit),
            number(value[2], where + "[2]", -limit, limit)};
}

void known_keys(const Json& object, const std::vector<std::string>& keys, const std::string& where) {
    for (auto it = object.begin(); it != object.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            refuse("there is no '" + it.key() + "' in " + where, did_you_mean(it.key(), keys));
}

// The rotation [pitch, yaw, roll] (Transform's degrees) that looks from `from` to `to`.
Vec3 look_at_rotation(const Vec3& from, const Vec3& to) {
    const Vec3 d = to - from;
    const float level = std::sqrt(d.x * d.x + d.z * d.z);
    if (level < 1.0e-6f && std::fabs(d.y) < 1.0e-6f)
        refuse("'lookAt' is where the head is", "Name a point some distance away, or give 'rotation'.");
    return {degrees(det::atan2(d.y, level)), level < 1.0e-6f ? 0.0f : degrees(det::atan2(-d.x, -d.z)), 0.0f};
}

// The heading of an orientation: its turn around +Y, read from the right vector, which pitch leaves level.
float heading_of(const Quat& q) {
    const Vec3 right = q.rotate(Vec3{1, 0, 0});
    return degrees(det::atan2(-right.z, right.x));
}

}  // namespace

struct XrPlay::Simulated {
    struct Key {
        u64 step = 0;
        Vec3 position;
        Vec3 rotation;
    };
    Vec3 position{0, kStandingHeight, 0};
    Vec3 rotation{};  // pitch, yaw, roll in degrees
    float roomWidth = 0, roomDepth = 0;
    bool floor = true;
    float eyeDistance = 0.063f;
    float fovLeft = 45, fovRight = 45, fovUp = 45, fovDown = 45;  // degrees
    int width = 1024, height = 1024;
    float refreshRate = 90;
    std::string state = "focused";
    bool controls = true;
    std::vector<Key> path;  // the first key is where the path started
    u64 pathStart = 0;
};

XrPlay::XrPlay() = default;

XrPlay::~XrPlay() {
    (void)openFrame_.end();
    if (session_) session_->close();
    pace(false);
}

void XrPlay::pace(bool headsetFrame) {
    paced_ = headsetFrame;
    // A D3D12 or Vulkan device presents with a swapchain of its own, which app_set_vsync does not reach (it only warns):
    // Engine::Impl::xr_after_runtime tells the renderer, from paced().
    if (!ownsWindow_ || app_window_presenter() == WindowPresenter::Device) return;
    if (headsetFrame && app_vsync()) {
        restoreVsync_ = app_set_vsync(false) || restoreVsync_;
    } else if (!headsetFrame && restoreVsync_) {
        app_set_vsync(true);
        restoreVsync_ = false;
    }
}

bool XrPlay::simulated() const { return simulated_ != nullptr; }

Result<void> XrPlay::start(const xr::SessionOptions& options, bool ownsWindow) {
    auto session = std::make_unique<xr::Session>();
    if (Result<void> started = session->start(options); !started) return started.error();
    session_ = std::move(session);
    ownsWindow_ = ownsWindow;
    return {};
}

void XrPlay::simulate(const Json& a, u64 step, bool localSpace) {
    known_keys(a,
               {"position", "rotation", "lookAt", "room", "floor", "eyeDistance", "fov", "size", "refreshRate", "state",
                "path", "controls"},
               "xr.simulate");
    Simulated next;
    if (simulated_) {
        next = *simulated_;
    } else if (localSpace) {
        next.floor = false;
        next.position = {};
    }
    if (auto it = a.find("floor"); it != a.end()) {
        if (!it->is_boolean())
            refuse("'floor' must be true or false", "{\"floor\": false} is a runtime with no floor.");
        next.floor = it->get<bool>();
    }
    if (auto it = a.find("position"); it != a.end()) next.position = vector(*it, "position", kFar);
    if (a.contains("rotation") && a.contains("lookAt"))
        refuse("'rotation' and 'lookAt' both say where the head looks", "Give one of the two.");
    if (auto it = a.find("rotation"); it != a.end()) next.rotation = vector(*it, "rotation", 36000);
    if (auto it = a.find("lookAt"); it != a.end())
        next.rotation = look_at_rotation(next.position, vector(*it, "lookAt", 1.0e6));
    if (auto it = a.find("room"); it != a.end()) {
        if (!it->is_object()) refuse("'room' must be {\"width\": m, \"depth\": m}", "0 by 0 is a runtime with none.");
        known_keys(*it, {"width", "depth"}, "'room'");
        next.roomWidth = it->contains("width") ? number((*it)["width"], "room.width", 0, 100) : 0.0f;
        next.roomDepth = it->contains("depth") ? number((*it)["depth"], "room.depth", 0, 100) : 0.0f;
    }
    if (auto it = a.find("eyeDistance"); it != a.end()) next.eyeDistance = number(*it, "eyeDistance", 0, 1);
    if (auto it = a.find("fov"); it != a.end()) {
        if (!it->is_object()) refuse("'fov' must be {\"left\", \"right\", \"up\", \"down\"} degrees", "Each is 45.");
        known_keys(*it, {"left", "right", "up", "down"}, "'fov'");
        for (const auto& [key, field] : {std::pair{"left", &next.fovLeft}, std::pair{"right", &next.fovRight},
                                         std::pair{"up", &next.fovUp}, std::pair{"down", &next.fovDown}})
            if (it->contains(key)) *field = number((*it)[key], std::string("fov.") + key, 1, 89);
    }
    if (auto it = a.find("size"); it != a.end()) {
        if (!it->is_array() || it->size() != 2) refuse("'size' must be [width, height] of one eye", "[1024, 1024]");
        next.width = static_cast<int>(number((*it)[0], "size[0]", 64, 8192));
        next.height = static_cast<int>(number((*it)[1], "size[1]", 64, 8192));
    }
    if (auto it = a.find("refreshRate"); it != a.end()) next.refreshRate = number(*it, "refreshRate", 30, 240);
    if (auto it = a.find("state"); it != a.end()) {
        const std::vector<std::string> states = {"focused", "visible", "asleep", "lost", "quit"};
        const std::string wanted = it->is_string() ? it->get<std::string>() : it->dump().substr(0, 40);
        if (std::find(states.begin(), states.end(), wanted) == states.end())
            refuse("there is no state '" + wanted + "'",
                   did_you_mean(wanted, states) + " It takes focused, visible, asleep, lost and quit.");
        next.state = wanted;
    }
    if (auto it = a.find("controls"); it != a.end()) {
        if (!it->is_boolean()) refuse("'controls' must be true or false", "{\"controls\": false}");
        next.controls = it->get<bool>();
    }
    // A new pose ends the path of an earlier call.
    if (a.contains("position") || a.contains("rotation") || a.contains("lookAt")) next.path.clear();
    if (auto it = a.find("path"); it != a.end()) {
        if (!it->is_array() || it->empty() || it->size() > kMaxPathKeys)
            refuse("'path' must be a list of 1 to 1000 keys",
                   "Example: {\"path\": [{\"step\": 60, \"position\": [1, 1.7, 0]}]}");
        next.path = {{0, next.position, next.rotation}};
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& key = (*it)[i];
            const std::string where = "path[" + std::to_string(i) + "]";
            if (!key.is_object() || !key.contains("step"))
                refuse("'" + where + "' must be {\"step\": n, \"position\"?, \"rotation\"?}",
                       "'step' counts fixed steps from this call.");
            known_keys(key, {"step", "position", "rotation"}, "'" + where + "'");
            const double at = key["step"].is_number_integer() ? key["step"].get<double>() : -1.0;
            Simulated::Key k = next.path.back();
            if (!(at >= 0 && at <= 1.0e9) || (at <= static_cast<double>(k.step) && !(i == 0 && at == 0)))
                refuse("'" + where + ".step' must be a whole number of steps after the key before it",
                       "Order the keys by step.");
            k.step = static_cast<u64>(at);
            if (key.contains("position")) k.position = vector(key["position"], where + ".position", kFar);
            if (key.contains("rotation")) k.rotation = vector(key["rotation"], where + ".rotation", 36000);
            if (k.step == 0)
                next.path.back() = k;
            else
                next.path.push_back(k);
        }
        next.pathStart = step;
    }
    if (!simulated_) simulated_ = std::make_unique<Simulated>();
    *simulated_ = std::move(next);
    stopping_ = false;
    tracking_.state = simulated_->state == "visible"  ? xr::SessionState::Visible
                      : simulated_->state == "asleep" ? xr::SessionState::Waiting
                      : simulated_->state == "lost"   ? xr::SessionState::Lost
                      : simulated_->state == "quit"   ? xr::SessionState::Off
                                                      : xr::SessionState::Focused;
}

void XrPlay::stop() {
    stopping_ = true;
    if (session_) session_->stop();
}

void XrPlay::recenter() { recentreAsked_ = true; }

std::array<int, 2> XrPlay::eye_size() const {
    if (simulated_) return {simulated_->width, simulated_->height};
    const xr::Info info = session_ ? session_->info() : xr::Info{};
    const auto side = [](u32 px) { return px > 0 ? static_cast<int>(std::min<u32>(px, 8192)) : 1024; };
    return {side(info.eyeWidth), side(info.eyeHeight)};
}

xr::Tracking XrPlay::sample_simulated(const Input& input, u64 step, double dt) {
    Simulated& s = *simulated_;
    Quat orientation = Quat::from_euler_deg(s.rotation);
    if (!s.path.empty()) {
        const u64 at = step > s.pathStart ? step - s.pathStart : 0;
        std::size_t next = 0;
        while (next < s.path.size() && s.path[next].step <= at) ++next;
        const Simulated::Key& from = s.path[next == 0 ? 0 : next - 1];
        s.position = from.position;
        s.rotation = from.rotation;
        orientation = Quat::from_euler_deg(s.rotation);
        if (next == s.path.size()) {
            s.path.clear();
        } else {
            const Simulated::Key& to = s.path[next];
            const float t = static_cast<float>(at - from.step) / static_cast<float>(to.step - from.step);
            s.position = lerp(from.position, to.position, t);
            orientation = slerp(orientation, Quat::from_euler_deg(to.rotation), t);
            s.rotation = orientation.to_euler_deg();
        }
    } else if (s.controls && s.state == "focused") {
        // The right button looks, W A S D walk inside the room and Q E crouch and rise.
        if (input.mouse_down(MouseButton::Right)) {
            const Vec2 moved = input.mouse_delta();
            s.rotation.y -= moved.x * kLookSpeed;
            s.rotation.x = std::clamp(s.rotation.x - moved.y * kLookSpeed, -89.0f, 89.0f);
        }
        const float ahead = (input.key_down(Key::W) ? 1.0f : 0.0f) - (input.key_down(Key::S) ? 1.0f : 0.0f);
        const float side = (input.key_down(Key::D) ? 1.0f : 0.0f) - (input.key_down(Key::A) ? 1.0f : 0.0f);
        const float rise = (input.key_down(Key::E) ? 1.0f : 0.0f) - (input.key_down(Key::Q) ? 1.0f : 0.0f);
        if (ahead != 0 || side != 0 || rise != 0) {
            const float length = kWalkSpeed * static_cast<float>(std::clamp(dt, 0.0, 0.1));
            const float yaw = radians(s.rotation.y);
            const float sine = det::sin(yaw), cosine = det::cos(yaw);
            s.position.x = std::clamp(s.position.x + length * (-sine * ahead + cosine * side), -kFar, kFar);
            s.position.z = std::clamp(s.position.z + length * (-cosine * ahead - sine * side), -kFar, kFar);
            s.position.y = std::clamp(s.position.y + length * rise, -kFar, kFar);
            if (s.roomWidth > 0) s.position.x = std::clamp(s.position.x, -s.roomWidth * 0.5f, s.roomWidth * 0.5f);
            if (s.roomDepth > 0) s.position.z = std::clamp(s.position.z, -s.roomDepth * 0.5f, s.roomDepth * 0.5f);
        }
        orientation = Quat::from_euler_deg(s.rotation);
    }

    xr::Tracking t;
    t.state = tracking_.state;
    t.floorOrigin = s.floor;
    t.closedByRuntime = s.state == "quit";
    t.boundsWidth = s.roomWidth;
    t.boundsDepth = s.roomDepth;
    t.head.position = s.position;
    t.head.orientation = orientation;
    t.head.positionValid = t.head.orientationValid = s.state != "lost" && s.state != "quit";
    t.head.tracked = s.state == "focused" || s.state == "visible";

    data_ = {};
    data_.shouldRender = t.head.tracked;
    data_.displayPeriod = static_cast<i64>(1.0e9 / static_cast<double>(s.refreshRate));
    data_.head = t.head;
    data_.eyeCount = 2;
    for (int i = 0; i < 2; ++i) {
        const float side = (i == 0 ? -0.5f : 0.5f) * s.eyeDistance;
        data_.eyes[static_cast<std::size_t>(i)].pose = t.head;
        data_.eyes[static_cast<std::size_t>(i)].pose.position = t.head.position + orientation.rotate(Vec3{side, 0, 0});
        data_.eyes[static_cast<std::size_t>(i)].fov = {radians(-s.fovLeft), radians(s.fovRight), radians(s.fovUp),
                                                       radians(-s.fovDown)};
    }
    return t;
}

void XrPlay::poll_session() {
    const xr::PollResult polled = session_->poll();
    closedByRuntime_ = closedByRuntime_ || polled.closedByRuntime;
    if (polled.recentred) {
        ++recentred_;
        centre_ = {};  // the runtime moved its origin: ours started from the one it had
        heading_ = 0;
    }
    if (stopping_ && ++stopFrames_ > kStopFrames) session_->close();
}

xr::Tracking XrPlay::sample_session() {
    poll_session();
    openFrame_ = session_->begin_frame();  // waits for the headset
    pace(static_cast<bool>(openFrame_));
    xr::Tracking t = tracking_;
    t.state = session_->state();
    t.closedByRuntime = closedByRuntime_;
    const xr::Info info = session_->info();
    t.floorOrigin = info.floorOrigin;
    t.boundsWidth = info.stageBounds ? info.stageBounds->width : 0.0f;
    t.boundsDepth = info.stageBounds ? info.stageBounds->depth : 0.0f;
    if (openFrame_) {
        data_ = openFrame_.data();
        t.head = data_.head;
    } else {
        data_ = {};
        t.head.tracked = false;
    }
    return t;
}

void XrPlay::apply_recentre(xr::Tracking& t) {
    if (recentreAsked_ && t.head.orientationValid) {
        recentreAsked_ = false;
        heading_ = heading_of(t.head.orientation);
        centre_ = t.head.positionValid ? Vec3{t.head.position.x, 0, t.head.position.z} : Vec3{};
        ++recentred_;
    }
    if (heading_ == 0 && centre_.x == 0 && centre_.z == 0) return;
    const Quat back = Quat::from_euler_deg({0, -heading_, 0});
    auto move = [&](xr::Pose& pose) {
        pose.position = back.rotate(pose.position - centre_);
        pose.orientation = normalize(back * pose.orientation);
    };
    move(t.head);
    move(data_.head);
    for (xr::Eye& eye : data_.eyes) move(eye.pose);
}

void XrPlay::frame_begin(Input& input, u64 step, double dt) {
    (void)openFrame_.end();
    if (done_) return;
    if (stopping_ && (!session_ || session_->state() == xr::SessionState::Off ||
                      session_->state() == xr::SessionState::Lost || session_->state() == xr::SessionState::Error)) {
        tracking_ = {};
        done_ = true;
        input.on_xr_tracking(tracking_);
        return;
    }
    xr::Tracking t = simulated_ ? sample_simulated(input, step, dt) : sample_session();
    apply_recentre(t);
    t.recentred = recentred_;
    if (t.state == xr::SessionState::Off) {
        done_ = true;
        xr::Tracking off;
        off.closedByRuntime = t.closedByRuntime;
        t = off;
    }
    tracking_ = t;
    input.on_xr_tracking(t);
    // A lost or broken session never comes back: it ends, now that the game has heard of it.
    if (t.state == xr::SessionState::Lost || t.state == xr::SessionState::Error) stopping_ = true;
}

void XrPlay::frame_end() { (void)openFrame_.end(); }

std::optional<xr::Tracking> XrPlay::frame_tracking() const {
    if (simulated_ || data_.eyeCount == 0 || !data_.head.orientationValid) return std::nullopt;
    xr::Tracking t = tracking_;
    t.head = data_.head;
    return t;
}

void XrPlay::idle() {
    (void)openFrame_.end();
    if (!session_) return;
    poll_session();
    openFrame_ = session_->begin_frame();
    pace(static_cast<bool>(openFrame_));
    // What a paused engine draws has the poses of the frame it is sent in.
    data_ = openFrame_ ? openFrame_.data() : xr::FrameData{};
    xr::Tracking seen;
    seen.head = data_.head;
    apply_recentre(seen);
    // What xr.info answers; the game hears of it when it runs again.
    tracking_.state = session_->state();
    tracking_.closedByRuntime = closedByRuntime_;
}

Json XrPlay::describe() const {
    Json out = Json::object({{"simulated", simulated_ != nullptr},
                             {"state", std::string(xr::to_string(tracking_.state))},
                             {"floorOrigin", tracking_.floorOrigin},
                             {"recentred", recentred_}});
    if (tracking_.boundsWidth > 0 && tracking_.boundsDepth > 0)
        out["bounds"] =
            Json::object({{"width", rounded(tracking_.boundsWidth)}, {"depth", rounded(tracking_.boundsDepth)}});
    if (tracking_.head.orientationValid)
        out["head"] = Json::object({{"position", vec_json(tracking_.head.position)},
                                    {"rotation", vec_json(tracking_.head.orientation.to_euler_deg())},
                                    {"tracked", tracking_.head.tracked}});
    if (const xr::Info info = session_ ? session_->info() : xr::Info{}; !info.graphicsApi.empty())
        out["images"] = Json::object({{"api", info.graphicsApi},
                                      {"gpu", info.gpu},
                                      {"format", info.imageFormat},
                                      {"width", info.imageWidth},
                                      {"height", info.imageHeight},
                                      {"count", info.imageCount}});
    if (simulated_) {
        out["views"] = Json::object({{"count", 2}, {"width", simulated_->width}, {"height", simulated_->height}});
        out["refreshRate"] = rounded(simulated_->refreshRate);
        out["eyeDistance"] = rounded(simulated_->eyeDistance);
    }
    return out;
}

xr::Pose xr_origin_pose(const XROrigin& settings, const xr::Tracking& tracking) {
    const bool seated = settings.space == XrSpace::Local;
    xr::Pose out = tracking.head;
    if (!tracking.head.positionValid) out.position = {};
    // A runtime without a floor (or a headset that only turns) still shows a standing game from standing height.
    if (!seated && (!tracking.floorOrigin || !tracking.head.positionValid))
        out.position.y += settings.heightWithoutFloor;
    return out;
}

void xr_apply_head(World& world, const xr::Tracking& tracking) {
    if (tracking.state == xr::SessionState::Off || !tracking.head.orientationValid) return;
    const Entity origin = xr_active_origin(world);
    const Entity head = xr_head_camera(world, origin);
    if (head == kNullEntity) return;
    const World& read = world;
    const xr::Pose pose = xr_origin_pose(*read.get<XROrigin>(origin), tracking);
    Vec3 position = pose.position;
    Quat orientation = pose.orientation;

    // Entities between the origin and the camera (a seat, a rig) keep their places: the camera takes what is left.
    std::vector<Entity> between;
    for (Entity p = world.parent(head); p != kNullEntity && p != origin; p = world.parent(p)) between.push_back(p);
    for (auto it = between.rbegin(); it != between.rend(); ++it) {
        const Transform* t = read.get<Transform>(*it);
        if (!t) continue;
        const Quat turn = Quat::from_euler_deg(t->rotation);
        const Vec3 moved = turn.conjugate().rotate(position - t->position);
        const float scale = t->scale.x != 0 ? t->scale.x : 1.0f;
        position = moved * (1.0f / scale);
        orientation = turn.conjugate() * orientation;
    }
    const Transform* current = read.get<Transform>(head);
    if (!current) return;
    const Vec3 rotation = normalize(orientation).to_euler_deg();
    if (current->position.x == position.x && current->position.y == position.y && current->position.z == position.z &&
        current->rotation.x == rotation.x && current->rotation.y == rotation.y && current->rotation.z == rotation.z)
        return;
    Transform* written = world.get<Transform>(head);
    written->position = position;
    written->rotation = rotation;
}

Result<void> Engine::Impl::xr_start() {
    if (xrPlay) {
        const xr::SessionState state = xrPlay->state();
        if (!xrPlay->stopping() && state != xr::SessionState::Lost && state != xr::SessionState::Error) return {};
        xrPlay.reset();       // ending, or the runtime went away: start again
        xrOffPending = true;  // the game hears that the old one ended, even if the new one does not start
    }
    xr::SessionOptions options = xr_session_options();
    if (renderer && xrImagesApi) {
        if (!xrGraphics) xrGraphics = render::make_xr_graphics(*xrImagesApi);
        xrGraphics->attach(renderer.get());
        options.graphics = xrGraphics;
        options.prepared = std::move(xrPrepared);
    }
    xrPrepared.reset();
    auto play = std::make_unique<XrPlay>();
    if (Result<void> started = play->start(options, windowed && !cfg.editorMode); !started) {
        xr_after_runtime();  // the session this one replaced no longer paces the window
        return started.error();
    }
    xrPlay = std::move(play);
    xr_after_runtime();
    return {};
}

std::optional<render::XrApi> Engine::Impl::xr_images_for(GpuBackend backend) const {
    if (cfg.xrImagesApi) return cfg.xrImagesApi;
    if (!windowed || cfg.editorMode) return std::nullopt;
    return render::xr_api_of(backend);
}

xr::SessionOptions Engine::Impl::xr_session_options() const {
    xr::SessionOptions options;
    if (!project.name.empty()) options.applicationName = project.name;
    if (const Entity origin = xr_active_origin(world); origin != kNullEntity) {
        const XrSpace space = world.get<XROrigin>(origin)->space;
        options.origin = space == XrSpace::Local   ? xr::OriginSpace::Local
                         : space == XrSpace::Stage ? xr::OriginSpace::Stage
                                                   : xr::OriginSpace::Floor;
    }
    return options;
}

void Engine::Impl::xr_prepare(GpuBackend backend, RendererDesc& desc) {
    xr_release_images();
    xrImagesApi = xr_images_for(backend);
    if (!xrImagesApi || !xrStartPending || xrReplay) return;
    xrGraphics = render::make_xr_graphics(*xrImagesApi);
    xr::SessionOptions options = xr_session_options();
    options.graphics = xrGraphics;
    Result<std::shared_ptr<xr::PreparedRuntime>> prepared = xr::prepare(options);
    if (!prepared) {
        // The first frame tries again and says why there is no headset (or that the game needs one).
        FA_INFO("xr", "no headset before the graphics device was made: {}", prepared.error().message);
        xrGraphics.reset();
        return;
    }
    xrPrepared = std::move(*prepared);
    desc.gpuAdapter = xrGraphics->adapter_request();
    if (windowed)
        if (const auto luid = xrGraphics->adapter_luid()) app_set_gpu_luid(luid->first, luid->second);
}

void Engine::Impl::xr_release_images() {
    xrPrepared.reset();
    if (xrGraphics) xrGraphics->attach(nullptr);  // destroys what it made with the renderer's device
    xrGraphics.reset();
    xrImagesApi.reset();
}

void Engine::Impl::xr_after_runtime() {
    if (xrGraphics) xrGraphics->restore_state();
    if (!windowed || cfg.editorMode) return;
    const bool paced = xrPlay && xrPlay->paced();
    app_set_minimised_wait(!paced);
    // A D3D12 or Vulkan window has a swapchain of its own, out of app_set_vsync's reach.
    if (windowClaimed && renderer) renderer->set_window_vsync(!paced && app_vsync());
}

void Engine::Impl::xr_frame_begin(double dt, int fixedSteps) {
    if (xrStartPending) {
        xrStartPending = false;
        if (Result<void> started = xr_start(); !started) {
            if (project.xr.start == "required") {
                FA_ERROR("xr", "this game needs a headset (factoria.json \"xr\": {{\"start\": \"required\"}}): {}",
                         started.error().to_string());
                startupProblems.push_back("xr: " + started.error().to_string());
                xrRequiredFailure = "This game needs a headset. " + started.error().to_string();
                quit = true;
            } else {
                FA_INFO("xr", "no headset, the game runs on the screen: {}", started.error().message);
            }
        }
    }
    if (std::exchange(xrOffPending, false) && !xrPlay) input.on_xr_tracking({});
    if (!xrPlay) return;
    xrPlay->frame_begin(input, fixedStep + static_cast<std::uint64_t>(std::max(fixedSteps, 0)), dt);
    if (xrPlay->done()) xrPlay.reset();
    xr_after_runtime();
}

void Engine::Impl::xr_drop() {
    xrPlay.reset();
    xr_after_runtime();
    xrOffPending = false;
    input.on_xr_tracking({});
    input.take_xr_events();
    scripts.set_xr_hold(false);
}

void Engine::Impl::xr_update_hold() {
    const xr::SessionState state = input.xr_tracking().state;
    // Lost and Error end the session by themselves: nothing would ever give the time back.
    scripts.set_xr_hold(project.xr.pauseUnfocused && state != xr::SessionState::Off &&
                        state != xr::SessionState::Focused && state != xr::SessionState::Lost &&
                        state != xr::SessionState::Error);
}

}  // namespace fa
