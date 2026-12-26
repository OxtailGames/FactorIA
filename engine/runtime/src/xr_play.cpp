#include "xr_play.h"

#include <algorithm>
#include <cmath>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/log.h"
#include "fa/core/profiler.h"
#include "fa/core/strings.h"
#include "fa/core/web_host.h"
#include "fa/platform/app.h"
#include "fa/platform/input.h"
#include "fa/platform/webxr.h"
#include "fa/platform/xr_hands.h"
#include "fa/platform/xr_types.h"
#include "fa/scene/components.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"
#include "xr_hand_look.h"
#include "xr_interaction_common.h"
#include "xr_performance_info.h"

namespace fa {

namespace {

constexpr float kStandingHeight = 1.7f;  // metres: the simulated head over a floor
constexpr float kWalkSpeed = 1.5f;       // metres per second, the simulated player's keys
constexpr float kLookSpeed = 0.2f;       // degrees per pixel of the mouse
constexpr float kFar = 1000.0f;          // metres a simulated pose may be from the origin
constexpr std::size_t kMaxPathKeys = 1000;
constexpr int kStopFrames = 600;      // a runtime that never answers a request to stop is closed after these frames
constexpr float kHandSpeed = 0.002f;  // metres per pixel of the mouse, a simulated hand moved with the keyboard held
constexpr float kHandWheel = 0.05f;   // metres per notch of the wheel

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

// "anchors": {move: {name: {position?, rotation?}}, lose: [names], find: [names], missing: [names]}.
void simulate_anchors(const Json& a, anchors::Simulated& sim) {
    constexpr const char* kExample =
        "{\"anchors\": {\"move\": {\"poster\": {\"position\": [0.02, 1.5, -2]}}, \"lose\": [\"poster\"]}}";
    if (!a.is_object()) refuse("'anchors' must be an object", kExample);
    known_keys(a, {"move", "lose", "find", "missing"}, "'anchors'");
    const auto names = [&](const char* key) {
        std::set<std::string> out;
        const auto it = a.find(key);
        if (it == a.end()) return out;
        if (!it->is_array() || it->size() > anchors::kMaxAnchors)
            refuse(std::string("'anchors.") + key + "' must be a list of anchor names", kExample);
        for (const Json& n : *it) {
            if (!n.is_string() || n.get<std::string>().size() > anchors::kMaxName)
                refuse(std::string("'anchors.") + key + "' must be a list of anchor names", kExample);
            out.insert(n.get<std::string>());
        }
        return out;
    };
    const auto there = [&](const std::string& name) {
        const anchors::SetPtr set = sim.set();
        if (set && set->find(name)) return;
        std::vector<std::string> known;
        if (set)
            for (const anchors::Anchor& x : set->anchors) known.push_back(x.name);
        refuse("there is no anchor '" + name.substr(0, 60) + "'",
               known.empty() ? "The game has made or loaded none yet; a request takes effect at the next frame."
                             : did_you_mean(name, known));
    };
    if (a.contains("missing")) sim.set_missing(names("missing"));
    if (auto it = a.find("move"); it != a.end()) {
        if (!it->is_object()) refuse("'anchors.move' must be {name: {position, rotation}}", kExample);
        for (const auto& [name, to] : it->items()) {
            there(name);
            if (!to.is_object()) refuse("'anchors.move' must be {name: {position, rotation}}", kExample);
            known_keys(to, {"position", "rotation"}, "'anchors.move'");
            const anchors::Anchor now = *sim.set()->find(name);
            const Vec3 position =
                to.contains("position") ? vector(to["position"], "anchors.move.position", kFar) : now.position;
            const Quat orientation = to.contains("rotation")
                                         ? Quat::from_euler_deg(vector(to["rotation"], "anchors.move.rotation", 36000))
                                         : now.orientation;
            sim.move(name, position, orientation);
        }
    }
    for (const bool tracked : {false, true})
        for (const std::string& name : names(tracked ? "find" : "lose")) {
            there(name);
            sim.set_tracked(name, tracked);
        }
}

// One hand of the simulated headset.
struct SimHand {
    xr::HandSource source = xr::HandSource::None;
    Vec3 position, rotation;                   // the grip, from the origin; degrees as Transform's
    std::optional<std::pair<Vec3, Vec3>> aim;  // position and rotation; unset: the grip's
    float trigger = 0, grip = 0;
    Vec2 stick, pad;
    u32 buttons = 0;
    xr::Gesture gesture = xr::Gesture::Open;
    float amount = 1;
    bool tracked = true;
};

constexpr const char* kHandExample =
    "{\"hands\": {\"right\": {\"position\": [0.2, 1.3, -0.4], \"trigger\": 1}, \"left\": {\"gesture\": \"pinch\"}}}";

Vec3 pair_of(const Json& value, const std::string& where) {
    if (!value.is_array() || value.size() != 2) refuse("'" + where + "' must be [x, y]", "Example: [0, 1]");
    return {number(value[0], where + "[0]", -1, 1), number(value[1], where + "[1]", -1, 1), 0};
}

Quat from_degrees(const Vec3& rotation) { return Quat::from_euler_deg(rotation); }

// Changes `hand` by what `value` names. `head`: where a hand that was not there appears beside.
void read_hand(const Json& value, SimHand& hand, const std::string& where, int side, const Vec3& headPosition,
               const Vec3& headRotation) {
    const bool gone = value.is_null() || (value.is_boolean() && !value.get<bool>());
    if (gone) {
        hand = SimHand{};
        return;
    }
    if (!value.is_object()) refuse("'" + where + "' must be an object, or false to take the hand away", kHandExample);
    known_keys(value,
               {"source", "position", "rotation", "aim", "trigger", "grip", "stick", "pad", "buttons", "gesture",
                "amount", "tracked"},
               "'" + where + "'");
    xr::HandSource source = hand.source == xr::HandSource::None ? xr::HandSource::Controller : hand.source;
    if (value.contains("gesture") || value.contains("amount")) source = xr::HandSource::Hand;
    if (auto it = value.find("source"); it != value.end()) {
        const std::string name = it->is_string() ? it->get<std::string>() : it->dump().substr(0, 40);
        if (!xr::hand_source_from_string(name, source))
            refuse("there is no source '" + name + "' in '" + where + "'",
                   did_you_mean(name, std::vector<std::string>{"controller", "hand", "none"}) +
                       " It takes controller, hand and none.");
    }
    if (source == xr::HandSource::None) {
        hand = SimHand{};
        return;
    }
    const bool bare = source == xr::HandSource::Hand;
    for (const char* key : {"trigger", "grip", "stick", "pad", "buttons"})
        if (bare && value.contains(key))
            refuse("'" + where + "." + key + "': a tracked hand has no controls of its own",
                   "Its pinch is the trigger and its fist the grip: give \"gesture\": \"pinch\" or \"fist\".");
    for (const char* key : {"gesture", "amount"})
        if (!bare && value.contains(key))
            refuse("'" + where + "." + key + "': a controller makes no gesture",
                   "Leave out \"source\": \"controller\", or give \"trigger\" and \"grip\".");
    if (hand.source == xr::HandSource::None) {
        const Quat heading = from_degrees({0, headRotation.y, 0});
        hand.position = headPosition + heading.rotate(Vec3{side == 0 ? -0.2f : 0.2f, -0.35f, -0.35f});
        hand.rotation = {0, headRotation.y, 0};
    }
    if (source != hand.source) {
        hand.trigger = hand.grip = 0;
        hand.stick = hand.pad = {};
        hand.buttons = 0;
        hand.gesture = xr::Gesture::Open;
        hand.amount = 1;
    }
    hand.source = source;
    if (auto it = value.find("position"); it != value.end()) hand.position = vector(*it, where + ".position", kFar);
    if (auto it = value.find("rotation"); it != value.end()) hand.rotation = vector(*it, where + ".rotation", 36000);
    if (auto it = value.find("aim"); it != value.end()) {
        if (it->is_null()) {
            hand.aim.reset();
        } else {
            if (!it->is_object()) refuse("'" + where + ".aim' must be {\"position\", \"rotation\"}", kHandExample);
            known_keys(*it, {"position", "rotation"}, "'" + where + ".aim'");
            std::pair<Vec3, Vec3> aim = hand.aim.value_or(std::pair{hand.position, hand.rotation});
            if (it->contains("position")) aim.first = vector((*it)["position"], where + ".aim.position", kFar);
            if (it->contains("rotation")) aim.second = vector((*it)["rotation"], where + ".aim.rotation", 36000);
            hand.aim = aim;
        }
    }
    if (auto it = value.find("trigger"); it != value.end()) hand.trigger = number(*it, where + ".trigger", 0, 1);
    if (auto it = value.find("grip"); it != value.end()) hand.grip = number(*it, where + ".grip", 0, 1);
    if (auto it = value.find("stick"); it != value.end()) {
        const Vec3 v = pair_of(*it, where + ".stick");
        hand.stick = {v.x, v.y};
    }
    if (auto it = value.find("pad"); it != value.end()) {
        const Vec3 v = pair_of(*it, where + ".pad");
        hand.pad = {v.x, v.y};
    }
    if (auto it = value.find("buttons"); it != value.end()) {
        std::vector<std::string> names;
        for (int b = 0; b < static_cast<int>(xr::Button::Count); ++b)
            names.emplace_back(xr::to_string(static_cast<xr::Button>(b)));
        if (!it->is_array() || it->size() > names.size())
            refuse("'" + where + ".buttons' must be a list of button names", "[\"primary\", \"menu\"]");
        hand.buttons = 0;
        for (const Json& entry : *it) {
            const std::string name = entry.is_string() ? entry.get<std::string>() : entry.dump().substr(0, 40);
            const auto found = std::find(names.begin(), names.end(), name);
            if (found == names.end())
                refuse("there is no button '" + name + "' in '" + where + ".buttons'", did_you_mean(name, names));
            hand.buttons |= xr::button_bit(static_cast<xr::Button>(found - names.begin()));
        }
    }
    if (auto it = value.find("gesture"); it != value.end()) {
        const std::vector<std::string> names = {"open", "pinch", "fist", "point"};
        const std::string name = it->is_string() ? it->get<std::string>() : it->dump().substr(0, 40);
        const auto found = std::find(names.begin(), names.end(), name);
        if (found == names.end())
            refuse("there is no gesture '" + name + "'",
                   did_you_mean(name, names) + " It takes open, pinch, fist and point.");
        hand.gesture = static_cast<xr::Gesture>(found - names.begin());
    }
    if (auto it = value.find("amount"); it != value.end()) hand.amount = number(*it, where + ".amount", 0, 1);
    if (auto it = value.find("tracked"); it != value.end()) {
        if (!it->is_boolean()) refuse("'" + where + ".tracked' must be true or false", "false: the pose is a guess.");
        hand.tracked = it->get<bool>();
    }
}

void read_hands(const Json& value, std::array<SimHand, xr::kHandCount>& hands, const std::string& where,
                const Vec3& headPosition, const Vec3& headRotation) {
    if (!value.is_object()) refuse("'" + where + "' must be {\"left\": {...}, \"right\": {...}}", kHandExample);
    known_keys(value, {"left", "right"}, "'" + where + "'");
    for (int side = 0; side < xr::kHandCount; ++side) {
        const std::string name(xr::to_string(static_cast<xr::Hand>(side)));
        if (auto it = value.find(name); it != value.end())
            read_hand(*it, hands[static_cast<std::size_t>(side)], where + "." + name, side, headPosition, headRotation);
    }
}

// The hand `t` of the way from one key of a path to the next: places and amounts move, what is held or shown changes at
// the key.
SimHand between(const SimHand& from, const SimHand& to, float t) {
    SimHand out = from;
    if (from.source != to.source) return out;
    const auto turn = [t](const Vec3& a, const Vec3& b) {
        return slerp(from_degrees(a), from_degrees(b), t).to_euler_deg();
    };
    out.position = lerp(from.position, to.position, t);
    out.rotation = turn(from.rotation, to.rotation);
    if (from.aim && to.aim)
        out.aim = std::pair{lerp(from.aim->first, to.aim->first, t), turn(from.aim->second, to.aim->second)};
    const auto mix = [t](float a, float b) { return a + (b - a) * t; };
    out.trigger = mix(from.trigger, to.trigger);
    out.grip = mix(from.grip, to.grip);
    out.stick = {mix(from.stick.x, to.stick.x), mix(from.stick.y, to.stick.y)};
    out.pad = {mix(from.pad.x, to.pad.x), mix(from.pad.y, to.pad.y)};
    if (from.gesture == to.gesture) out.amount = mix(from.amount, to.amount);
    return out;
}

// What a simulated hand is to the game.
xr::HandState hand_state(const SimHand& s, int side, bool focused) {
    xr::HandState out;
    // A runtime gives no controller to a game without the focus; a hand it tracks is still seen.
    if (s.source == xr::HandSource::None || (!focused && s.source == xr::HandSource::Controller)) return out;
    out.source = s.source;
    const xr::Pose grip{s.position, from_degrees(s.rotation), true, true, s.tracked};
    if (s.source == xr::HandSource::Hand) {
        out.joints = xr::make_hand(static_cast<xr::Hand>(side), grip, s.gesture, s.amount);
        // It points as a simulated controller does, along its rotation; a tracked one's ray follows its fingers.
        out.aim.pose = {xr::hand_aim(out.joints).position, grip.orientation, true, true, s.tracked};
        if (s.aim) out.aim.pose = {s.aim->first, from_degrees(s.aim->second), true, true, s.tracked};
        return out;
    }
    out.controls = {s.buttons, s.trigger, s.grip, s.stick, s.pad};
    out.grip.pose = grip;
    out.aim.pose = grip;
    if (s.aim) out.aim.pose = {s.aim->first, from_degrees(s.aim->second), true, true, s.tracked};
    return out;
}

// How fast a pose moved since the frame before, when the runtime does not say.
void derive_velocity(xr::MovingPose& moving, xr::Pose& before, double dt) {
    const xr::Pose now = moving.pose;
    if (dt > 0 && before.positionValid && now.positionValid && !moving.velocityValid) {
        moving.velocity = (now.position - before.position) * static_cast<float>(1.0 / dt);
        moving.velocityValid = true;
    }
    if (dt > 0 && before.orientationValid && now.orientationValid && !moving.angularValid) {
        Quat turn = now.orientation * before.orientation.conjugate();
        if (turn.w < 0) turn = {-turn.x, -turn.y, -turn.z, -turn.w};
        const float sine = std::sqrt(turn.x * turn.x + turn.y * turn.y + turn.z * turn.z);
        if (sine > 1e-7f) {
            const float speed = 2.0f * det::atan2(sine, turn.w) / (sine * static_cast<float>(dt));
            moving.angularVelocity = {turn.x * speed, turn.y * speed, turn.z * speed};
        }
        moving.angularValid = true;
    }
    before = now;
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
        std::array<SimHand, xr::kHandCount> hands;
    };
    std::array<SimHand, xr::kHandCount> hands;
    std::array<bool, xr::kHandCount> keyboardPressed{};  // the trigger and grip are the mouse buttons' to let go
    std::optional<Vec3> gaze;                            // rotation of the eyes, from the head's place
    Vec3 position{0, kStandingHeight, 0};
    Vec3 rotation{};  // pitch, yaw, roll in degrees
    float roomWidth = 0, roomDepth = 0;
    bool floor = true;
    float eyeDistance = 0.063f;
    float fovLeft = 45, fovRight = 45, fovUp = 45, fovDown = 45;  // degrees
    int width = 1024, height = 1024;
    float refreshRate = 90;
    std::string state = "focused";
    std::string realWorld = "pattern";  // what stands for the room where the headset sees through; "none": it cannot
    std::array<xr::Access, xr::kNeedCount> access{xr::Access::Granted, xr::Access::Granted};  // what the player said
    bool controls = true;
    std::vector<Key> path;  // the first key is where the path started
    u64 pathStart = 0;
    real_room::RoomPtr room;  // null: nothing is said of the room
    anchors::Simulated anchors;
    SimulatedDepth depth;
    real_light::Estimate light;  // valid: xr.simulate gave one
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
                "path", "controls", "hands", "gaze", "realWorld", "anchors", "permissions", "depth", "light"},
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
        if (it->is_object()) {
            known_keys(*it, {"width", "depth", "pieces", "set", "remove"}, "'room'");
            const bool area = it->contains("width") || it->contains("depth");
            if (area || (!it->contains("pieces") && !it->contains("set") && !it->contains("remove"))) {
                next.roomWidth = it->contains("width") ? number((*it)["width"], "room.width", 0, 100) : 0.0f;
                next.roomDepth = it->contains("depth") ? number((*it)["depth"], "room.depth", 0, 100) : 0.0f;
            }
        } else if (!it->is_string() && !it->is_null()) {
            refuse("'room' must be {\"width\", \"depth\"}, {\"pieces\"}, {\"set\", \"remove\"}, a preset or a file",
                   "{\"room\": \"livingRoom\"}; \"none\" takes the room away.");
        }
        next.room = xr_simulated_room(*it, next.room);
    }
    if (auto it = a.find("anchors"); it != a.end()) simulate_anchors(*it, next.anchors);
    if (auto it = a.find("depth"); it != a.end()) next.depth = xr_simulated_depth(*it);
    if (auto it = a.find("light"); it != a.end()) next.light = xr_simulated_light(*it);
    if (auto it = a.find("permissions"); it != a.end()) {
        const char* example = "{\"permissions\": {\"room\": \"refused\"}}; each is granted (the start), refused, "
                              "asking or unavailable.";
        if (!it->is_object()) refuse("'permissions' must be {\"room\", \"anchors\"}", example);
        known_keys(*it, {"room", "anchors"}, "'permissions'");
        for (const auto& [key, value] : it->items()) {
            xr::Need need{};
            xr::Access access{};
            if (!xr::need_from_string(key, need) || !value.is_string() ||
                !xr::access_from_string(value.get<std::string>(), access) || access == xr::Access::NotAsked)
                refuse("'permissions." + key + "' must be granted, refused, asking or unavailable", example);
            next.access[static_cast<std::size_t>(need)] = access;
        }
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
    if (auto it = a.find("realWorld"); it != a.end()) {
        const std::string wanted = it->is_string() ? it->get<std::string>() : std::string();
        Color colour;
        if (wanted != "pattern" && wanted != "none" && !parse_color(wanted, colour) &&
            (wanted.find('.') == std::string::npos || wanted.size() > 1000))
            refuse("'realWorld' must be \"pattern\", a colour, the path of a picture of the project, or \"none\"",
                   "{\"realWorld\": \"#808080\"} or {\"realWorld\": \"textures/room.png\"}; \"none\" is a headset "
                   "that cannot see through.");
        // Anything with a dot that is no colour is a picture: one that is not there would draw as plain white.
        if (wanted != "pattern" && wanted != "none" && !parse_color(wanted, colour) && !fs::exists(wanted)) {
            std::vector<std::string> pictures;
            for (const char* ending : {".png", ".jpg", ".jpeg"})
                for (std::string& path : fs::list("", true, ending)) pictures.push_back(std::move(path));
            refuse("'realWorld': there is no picture '" + wanted.substr(0, 200) + "' in the project",
                   did_you_mean(wanted, pictures) + " The path is from the project's folder, as in factoria.json.");
        }
        next.realWorld = wanted;
    }
    if (auto it = a.find("controls"); it != a.end()) {
        if (!it->is_boolean()) refuse("'controls' must be true or false", "{\"controls\": false}");
        next.controls = it->get<bool>();
    }
    if (auto it = a.find("hands"); it != a.end()) read_hands(*it, next.hands, "hands", next.position, next.rotation);
    if (auto it = a.find("gaze"); it != a.end()) {
        if (it->is_null() || (it->is_boolean() && !it->get<bool>())) {
            next.gaze.reset();
        } else {
            if (!eyeGaze_)
                refuse("'gaze': this game does not ask where the eyes look",
                       "Set factoria.json \"xr\": {\"eyeGaze\": true}: a headset asks the player before it says.");
            if (!it->is_object() || it->size() != 1 || (!it->contains("rotation") && !it->contains("lookAt")))
                refuse("'gaze' must be {\"rotation\": [p, y, r]} or {\"lookAt\": [x, y, z]}, or false",
                       "{\"gaze\": {\"lookAt\": [0, 1, -2]}}");
            next.gaze = it->contains("rotation")
                            ? vector((*it)["rotation"], "gaze.rotation", 36000)
                            : look_at_rotation(next.position, vector((*it)["lookAt"], "gaze.lookAt", 1.0e6));
        }
    }
    // A new pose ends the path of an earlier call.
    if (a.contains("position") || a.contains("rotation") || a.contains("lookAt") || a.contains("hands"))
        next.path.clear();
    if (auto it = a.find("path"); it != a.end()) {
        if (!it->is_array() || it->empty() || it->size() > kMaxPathKeys)
            refuse("'path' must be a list of 1 to 1000 keys",
                   "Example: {\"path\": [{\"step\": 60, \"position\": [1, 1.7, 0]}]}");
        next.path = {{0, next.position, next.rotation, next.hands}};
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& key = (*it)[i];
            const std::string where = "path[" + std::to_string(i) + "]";
            if (!key.is_object() || !key.contains("step"))
                refuse("'" + where + "' must be {\"step\": n, \"position\"?, \"rotation\"?, \"hands\"?}",
                       "'step' counts fixed steps from this call.");
            known_keys(key, {"step", "position", "rotation", "hands"}, "'" + where + "'");
            const double at = key["step"].is_number_integer() ? key["step"].get<double>() : -1.0;
            Simulated::Key k = next.path.back();
            if (!(at >= 0 && at <= 1.0e9) || (at <= static_cast<double>(k.step) && !(i == 0 && at == 0)))
                refuse("'" + where + ".step' must be a whole number of steps after the key before it",
                       "Order the keys by step.");
            k.step = static_cast<u64>(at);
            if (key.contains("position")) k.position = vector(key["position"], where + ".position", kFar);
            if (key.contains("rotation")) k.rotation = vector(key["rotation"], where + ".rotation", 36000);
            if (key.contains("hands")) read_hands(key["hands"], k.hands, where + ".hands", k.position, k.rotation);
            if (k.step == 0)
                next.path.back() = k;
            else
                next.path.push_back(k);
        }
        next.pathStart = step;
    }
    if (!simulated_) simulated_ = std::make_unique<Simulated>();
    // A hand a call puts somewhere else jumped there: it was not thrown.
    if (a.contains("hands")) previous_ = {};
    *simulated_ = std::move(next);
    stopping_ = false;
    tracking_.state = simulated_->state == "visible"  ? xr::SessionState::Visible
                      : simulated_->state == "asleep" ? xr::SessionState::Waiting
                      : simulated_->state == "lost"   ? xr::SessionState::Lost
                      : simulated_->state == "quit"   ? xr::SessionState::Off
                                                      : xr::SessionState::Focused;
}

bool XrPlay::can_see_through() const {
    if (simulated_) return simulated_->realWorld != "none";
    return session_ && !waiting() && !session_->info().passthrough.empty();
}

std::string XrPlay::simulated_real_world() const { return simulated_ ? simulated_->realWorld : std::string(); }

void XrPlay::set_see_through(bool on) {
    seeingThrough_ = on;
    if (session_) session_->set_passthrough(on);
}

void XrPlay::set_real_wanted(bool depth, bool hands, bool light) {
    depthWanted_ = depth;
    handsInDepth_ = hands;
    lightWanted_ = light;
    if (!session_) return;
    session_->set_depth_wanted(depth, hands);
    session_->set_light_wanted(light);
}

// Like a headset that needs the permission of its room for them, and tells them only to a game that asks.
void XrPlay::sample_real() {
    const bool allowed = simulated_->access[static_cast<std::size_t>(xr::Need::Room)] == xr::Access::Granted &&
                         data_.head.orientationValid;
    data_.depth = depthWanted_ && allowed ? xr_simulated_depth_frame(simulated_->depth, data_) : real_depth::Frame{};
    data_.light = lightWanted_ && data_.head.orientationValid ? simulated_->light : real_light::Estimate{};
}

void XrPlay::real_sense(double dt) {
    // A headset that cannot leave the hands out of its own picture still can with one in memory.
    if (!handsInDepth_) data_.depth = xr_without_hands(data_.depth, data_.hands);
    realLight_.update(data_.light, lightWanted_, dt);
}

void XrPlay::set_room_wanted(bool on) {
    wantedRoom_ = wantedRoom_ || on;
    roomOn_ = on;
    if (session_) session_->set_room_wanted(on);
}

xr::Access XrPlay::access(xr::Need need) {
    if (!(need == xr::Need::Room ? wantedRoom_ : wantedAnchors_)) return xr::Access::NotAsked;
    if (simulated_) return simulated_->access[static_cast<std::size_t>(need)];
    return session_ ? session_->access(need) : xr::Access::NotAsked;
}

void XrPlay::stop() {
    stopping_ = true;
    if (session_) session_->stop();
}

void XrPlay::recenter() { recentreAsked_ = true; }

std::array<int, 2> XrPlay::eye_size() const {
    if (simulated_) return {simulated_->width, simulated_->height};
    const xr::Info info = session_ ? session_->info() : xr::Info{};
    const auto side = [this](u32 px, u32 most) { return px > 0 ? scaled_eye_side(px, renderScale_, most) : 1024; };
    return {side(info.eyeWidth, info.maxEyeWidth), side(info.eyeHeight, info.maxEyeHeight)};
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
        s.hands = from.hands;
        orientation = Quat::from_euler_deg(s.rotation);
        if (next == s.path.size()) {
            s.path.clear();
        } else {
            const Simulated::Key& to = s.path[next];
            const float t = static_cast<float>(at - from.step) / static_cast<float>(to.step - from.step);
            s.position = lerp(from.position, to.position, t);
            orientation = slerp(orientation, Quat::from_euler_deg(to.rotation), t);
            s.rotation = orientation.to_euler_deg();
            for (std::size_t h = 0; h < s.hands.size(); ++h) s.hands[h] = between(from.hands[h], to.hands[h], t);
        }
    } else if (s.controls && s.state == "focused") {
        const Vec3 headBefore = s.position;
        const float yawBefore = s.rotation.y;
        // Z and C hold the left and the right hand: the mouse moves it, the wheel takes it further or nearer, and the
        // mouse buttons are its trigger and grip.
        const std::array<bool, 2> holding = {input.key_down(Key::Z), input.key_down(Key::C)};
        // The right button looks, W A S D walk inside the room and Q E crouch and rise.
        if (input.mouse_down(MouseButton::Right) && !holding[0] && !holding[1]) {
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
        // Hands go with the body: what walking and turning did to the head, they do too.
        const Quat turned = from_degrees({0, s.rotation.y - yawBefore, 0});
        for (std::size_t h = 0; h < s.hands.size(); ++h) {
            SimHand& hand = s.hands[h];
            if (hand.source != xr::HandSource::None) {
                hand.position = s.position + turned.rotate(hand.position - headBefore);
                hand.rotation.y += s.rotation.y - yawBefore;
                if (hand.aim) {
                    hand.aim->first = s.position + turned.rotate(hand.aim->first - headBefore);
                    hand.aim->second.y += s.rotation.y - yawBefore;
                }
            }
            if (holding[h]) {
                if (hand.source == xr::HandSource::None)
                    read_hand(Json::object(), hand, "", static_cast<int>(h), s.position, s.rotation);
                const Vec2 moved = input.mouse_delta();
                const Vec3 step = orientation.rotate(
                    Vec3{moved.x * kHandSpeed, -moved.y * kHandSpeed, -input.mouse_wheel() * kHandWheel});
                hand.position = hand.position + step;
                if (hand.aim) hand.aim->first = hand.aim->first + step;
                if (hand.source == xr::HandSource::Controller) {
                    hand.trigger = input.mouse_down(MouseButton::Left) ? 1.0f : 0.0f;
                    hand.grip = input.mouse_down(MouseButton::Right) ? 1.0f : 0.0f;
                } else {
                    hand.gesture = input.mouse_down(MouseButton::Right)  ? xr::Gesture::Fist
                                   : input.mouse_down(MouseButton::Left) ? xr::Gesture::Pinch
                                                                         : xr::Gesture::Open;
                }
                s.keyboardPressed[h] = true;
            } else if (std::exchange(s.keyboardPressed[h], false)) {
                hand.trigger = hand.grip = 0;
                hand.gesture = xr::Gesture::Open;
            }
        }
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
    for (std::size_t h = 0; h < data_.hands.size(); ++h)
        data_.hands[h] = hand_state(s.hands[h], static_cast<int>(h), s.state == "focused");
    if (s.gaze && s.state == "focused") data_.gaze = {t.head.position, from_degrees(*s.gaze), true, true, true};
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
    const auto asked = std::chrono::steady_clock::now();
    openFrame_ = session_->begin_frame();  // waits for the headset
    begun_ = std::chrono::steady_clock::now();
    waitMs_ = std::chrono::duration<double, std::milli>(begun_ - asked).count();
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
    auto move = [&](xr::Pose& pose) { move_to_centre(pose); };
    move(t.head);
    move(data_.head);
    for (xr::Eye& eye : data_.eyes) move(eye.pose);
    for (real_depth::View& view : data_.depth.views) move(view.pose);
    data_.light.toMain = back.rotate(data_.light.toMain);
    const auto move_hand = [&](xr::HandState& hand) {
        for (xr::MovingPose* moving : {&hand.grip, &hand.aim}) {
            if (moving->pose.positionValid || moving->pose.orientationValid) move(moving->pose);
            moving->velocity = back.rotate(moving->velocity);
            moving->angularVelocity = back.rotate(moving->angularVelocity);
        }
        if (!hand.joints.active) return;
        for (xr::Joint& joint : hand.joints.joints) {
            joint.position = back.rotate(joint.position - centre_);
            joint.orientation = normalize(back * joint.orientation);
        }
    };
    for (xr::HandState& hand : data_.hands) move_hand(hand);
    if (data_.gaze.orientationValid) move(data_.gaze);
}

void XrPlay::move_to_centre(xr::Pose& pose) const {
    if (heading_ == 0 && centre_.x == 0 && centre_.z == 0) return;
    const Quat back = Quat::from_euler_deg({0, -heading_, 0});
    pose.position = back.rotate(pose.position - centre_);
    pose.orientation = normalize(back * pose.orientation);
}

void XrPlay::latch() {
    if (simulated_ || !session_ || !session_->latch(openFrame_)) return;
    // Only what is drawn: the step has read its head already (tracking_).
    const xr::FrameData& fresh = openFrame_.data();
    data_.head = fresh.head;
    data_.eyes = fresh.eyes;
    data_.eyeCount = fresh.eyeCount;
    data_.posesReadTime = fresh.posesReadTime;
    data_.shouldRender = fresh.shouldRender;
    move_to_centre(data_.head);
    for (xr::Eye& eye : data_.eyes) move_to_centre(eye.pose);
}

void XrPlay::submit_eyes(const xr::EyeImages& images) {
    if (!session_ || !openFrame_) return;
    session_->submit(openFrame_, images);
    eyeDepthSent_ = images.depth[0] != nullptr;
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
    if (waiting()) {
        poll_session();
        if (waiting()) return;  // no click yet: the game has heard of no headset
    }
    xr::Tracking t = simulated_ ? sample_simulated(input, step, dt) : sample_session();
    if (simulated_) sample_real();  // before the recentre, which moves what it says as it moves the eyes
    apply_recentre(t);
    // Hands and gaze of this frame: what a tracked hand lacks is made from its joints, and everything the step reads is
    // rounded to what a recording keeps.
    for (std::size_t h = 0; h < data_.hands.size(); ++h) {
        xr::HandState& hand = data_.hands[h];
        xr::complete_hand(hand, h == 0 ? xr::Hand::Left : xr::Hand::Right,
                          handsAsControllers_ && t.state == xr::SessionState::Focused, gestures_[h]);
        derive_velocity(hand.grip, previous_[h][0], dt);
        derive_velocity(hand.aim, previous_[h][1], dt);
        t.hands[h] = hand;
        xr::quantise_hand(t.hands[h]);
    }
    t.gaze = xr::quantised(data_.gaze);
    t.recentred = recentred_;
    if (t.state == xr::SessionState::Off) {
        done_ = true;
        xr::Tracking off;
        off.closedByRuntime = t.closedByRuntime;
        t = off;
    }
    if (t.state != xr::SessionState::Off && t.state != xr::SessionState::Lost && t.state != xr::SessionState::Error)
        for (std::size_t n = 0; n < t.access.size(); ++n) t.access[n] = access(static_cast<xr::Need>(n));
    tracking_ = t;
    real_sense(dt);  // after the hands have their joints
    input.on_xr_tracking(t);
    pass_anchors();
    feed_room(input, t.state);
    feed_anchors(input, t.state);
    // A lost or broken session never comes back: it ends, now that the game has heard of it.
    if (t.state == xr::SessionState::Lost || t.state == xr::SessionState::Error) stopping_ = true;
}

void XrPlay::relabel(const std::string& buttonText) {
    if (session_) session_->relabel(buttonText);
}

void XrPlay::haptics(const std::vector<HapticRequest>& requests) {
    if (!session_) return;
    // A game that lost the focus vibrates nothing, and what it had playing stops.
    if (tracking_.state != xr::SessionState::Focused) {
        if (vibrating_) session_->stop_haptics();
        vibrating_ = false;
        return;
    }
    for (const HapticRequest& r : requests) {
        const xr::Hand hand = r.hand == 0 ? xr::Hand::Left : xr::Hand::Right;
        // 0 seconds (input.stopRumble, an amplitude of 0) ends what plays; it is not the shortest pulse.
        if (r.seconds > 0) {
            session_->haptic(hand, r.amplitude, r.seconds, r.frequency);
            vibrating_ = true;
        } else {
            session_->stop_haptics(hand);
        }
    }
}

real_room::RoomPtr XrPlay::source_room() const {
    if (simulated_)  // like a headset, it tells the room only to a game that asks for it
        return roomOn_ && simulated_->access[static_cast<std::size_t>(xr::Need::Room)] == xr::Access::Granted
                   ? simulated_->room
                   : nullptr;
    return session_ ? session_->room() : nullptr;
}

anchors::SetPtr XrPlay::source_anchors() const {
    if (simulated_) return simulated_->anchors.set();  // refusals too: one set whatever the player answers
    if (!session_) return nullptr;
    const anchors::SetPtr set = session_->anchors();
    return set ? set : refusedAnchors_.set();
}

void XrPlay::anchor_requests(const std::vector<anchors::Request>& requests) {
    const Quat forth = Quat::from_euler_deg({0, heading_, 0});
    for (const anchors::Request& asked : requests) {
        anchors::Request r = asked;
        if (r.kind == anchors::Request::Kind::Create && (heading_ != 0 || centre_.x != 0 || centre_.z != 0)) {
            r.position = forth.rotate(r.position) + centre_;
            r.orientation = normalize(forth * r.orientation);
        }
        constexpr std::size_t kMaxHeld = 256;
        if (heldAnchors_.size() < kMaxHeld) heldAnchors_.push_back(r);
    }
    wantedAnchors_ = wantedAnchors_ || !requests.empty();
    pass_anchors();
}

void XrPlay::pass_anchors() {
    if (heldAnchors_.empty()) return;
    const xr::Access allowed = access(xr::Need::Anchors);
    if (allowed == xr::Access::Asking) return;  // kept until the player answers
    for (const anchors::Request& r : std::exchange(heldAnchors_, {})) {
        if (allowed == xr::Access::Granted && simulated_) {
            simulated_->anchors.apply(r);
            continue;
        }
        const bool refused = allowed == xr::Access::Refused;
        if (!refused && !simulated_ && (!session_ || session_->anchor_request(r))) continue;
        const char* const why = refused ? "the player did not allow anchors (game.xr.permission(\"anchors\"))"
                                        : "this headset or browser keeps no anchors here (docs/XR_MIXED_REALITY.md, "
                                          "\"Anchors\": the project setting \"xr\": {\"anchors\": true})";
        if (simulated_)
            simulated_->anchors.deny(r, why);
        else if (r.kind == anchors::Request::Kind::Remove)
            refusedAnchors_.remove(r.name);
        else
            refusedAnchors_.fail(r.name, why);
    }
}

void XrPlay::feed_anchors(Input& input, xr::SessionState state) {
    if (state == xr::SessionState::Off || state == xr::SessionState::Lost || state == xr::SessionState::Error) return;
    const anchors::SetPtr source = source_anchors();
    if (source != anchorSource_ || anchorRecentred_ != recentred_) {
        anchorSource_ = source;
        anchorRecentred_ = recentred_;
        if (!source || (heading_ == 0 && centre_.x == 0 && centre_.z == 0)) {
            anchorShown_ = source;
        } else {
            const Quat back = Quat::from_euler_deg({0, -heading_, 0});
            anchors::Set moved = *source;
            for (anchors::Anchor& a : moved.anchors) {
                a.position = back.rotate(a.position - centre_);
                a.orientation = normalize(back * a.orientation);
            }
            anchorShown_ = std::make_shared<const anchors::Set>(std::move(moved));
        }
    }
    input.on_xr_anchors(anchorShown_);
}

std::optional<xr::Tracking> XrPlay::frame_tracking() const {
    if (simulated_ || data_.eyeCount == 0 || !data_.head.orientationValid) return std::nullopt;
    xr::Tracking t = tracking_;
    t.head = data_.head;
    return t;
}

void XrPlay::frame_end(const std::vector<HapticRequest>& requests) {
    haptics(requests);
    if (!openFrame_) {
        if (simulated_) {  // no display to miss a frame of, but its period is the budget
            XrFrameSample made;
            made.displayPeriod = data_.displayPeriod;
            made.drawn = true;  // the eyes are drawn: a GPU time given to it moves the dynamic foveation
            timing_.frame(made);
        }
        return;
    }
    XrFrameSample sample;
    sample.displayTime = data_.displayTime;
    sample.displayPeriod = data_.displayPeriod;
    sample.posesReadTime = data_.posesReadTime;
    sample.drawn = data_.shouldRender;
    sample.waitMs = waitMs_;
    sample.cpuMs = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begun_).count();
    (void)openFrame_.end();
    timing_.frame(sample);
    // In the profiler (perf.profile): the wait for the headset as a zone, and a frame over the display's period.
    if (Profiler::on()) {
        Profiler::get().add_zone("headset:wait", waitMs_);
        const double spent = std::max(*sample.cpuMs, timing_.gpu_ms().value_or(0.0));
        if (timing_.budget_ms() > 0.0 && spent > timing_.budget_ms())
            Profiler::get().add_over_budget("headset.frame", spent, timing_.budget_ms());
    }
}

void XrPlay::idle(const std::vector<HapticRequest>& requests) {
    (void)openFrame_.end();
    if (!session_) return;
    poll_session();
    haptics(requests);
    const auto asked = std::chrono::steady_clock::now();
    openFrame_ = session_->begin_frame();  // waits for the headset, paused or not
    begun_ = std::chrono::steady_clock::now();
    waitMs_ = std::chrono::duration<double, std::milli>(begun_ - asked).count();
    pace(static_cast<bool>(openFrame_));
    // What a paused engine draws has the poses of the frame it is sent in.
    data_ = openFrame_ ? openFrame_.data() : xr::FrameData{};
    xr::Tracking seen;
    seen.head = data_.head;
    apply_recentre(seen);
    real_sense(0.0);
    // What xr.info answers; the game hears of it when it runs again.
    tracking_.state = session_->state();
    tracking_.closedByRuntime = closedByRuntime_;
}

Json XrPlay::describe() const {
    Json out = Json::object({{"simulated", simulated_ != nullptr},
                             {"state", std::string(xr::to_string(state()))},
                             {"floorOrigin", tracking_.floorOrigin},
                             {"recentred", recentred_}});
    if (waiting())
        if (const std::optional<Error> why = session_->info().problem)
            out["problem"] = Json::object({{"message", why->message}, {"hint", why->hint}});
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
    if (const real_room::RoomPtr room = source_room()) out["room"] = Json::object({{"pieces", room->pieces.size()}});
    if (const anchors::SetPtr set = source_anchors(); set && !set->anchors.empty())
        out["anchors"] = set->anchors.size();
    for (std::size_t n = 0; n < tracking_.access.size(); ++n)
        if (tracking_.access[n] != xr::Access::NotAsked)
            out["permissions"][std::string(xr::to_string(static_cast<xr::Need>(n)))] =
                std::string(xr::to_string(tracking_.access[n]));
    Json real = Json::object({{"available", can_see_through()}, {"on", seeingThrough_}});
    if (simulated_) {
        real["method"] = can_see_through() ? "simulated" : "";
        real["realWorld"] = simulated_->realWorld;
    } else if (session_) {
        real["method"] = session_->info().passthrough;
    }
    out["passthrough"] = real;
    const bool depthHere =
        simulated_ ? simulated_->depth.picture != nullptr : session_ && session_->info().environmentDepth;
    Json depth = Json::object({{"available", depthHere}, {"on", data_.depth.picture != nullptr}});
    // Distances the engine holds (simulated, a browser's) can be cut; a headset's image only where it cuts them itself.
    depth["handsCanBeLeftOut"] = depthHere && (simulated_ || session_->info().environmentDepthWithoutHands);
    if (data_.depth.picture) depth["size"] = Json::array({data_.depth.picture->width, data_.depth.picture->height});
    out["environmentDepth"] = depth;
    const bool lightHere = simulated_ ? simulated_->light.valid : session_ && session_->info().lightEstimation;
    Json light = Json::object({{"available", lightHere}, {"on", realLight_.weight > 0.0f}});
    if (realLight_.weight > 0.0f) {
        light["weight"] = rounded(realLight_.weight);
        light["ambient"] = vec_json(realLight_.light.ambient);
        if (realLight_.light.hasMain) {
            light["direction"] = vec_json(realLight_.light.toMain);
            light["color"] = vec_json(realLight_.light.mainColor);
        }
    }
    out["lightEstimation"] = light;
    Json hands = Json::object();
    for (std::size_t h = 0; h < tracking_.hands.size(); ++h) {
        const xr::HandState& hand = tracking_.hands[h];
        Json one = Json::object({{"source", std::string(xr::to_string(hand.source))}});
        if (session_) {
            const std::string profile = session_->info().profiles[h];
            if (!profile.empty()) one["profile"] = profile;
        }
        if (hand.grip.pose.positionValid) {
            one["position"] = vec_json(hand.grip.pose.position);
            one["tracked"] = hand.grip.pose.tracked;
        }
        hands[std::string(xr::to_string(static_cast<xr::Hand>(h)))] = one;
    }
    out["hands"] = hands;
    if (session_) {
        const xr::Info info = session_->info();
        out["handTracking"] = info.handTracking;
        if (!info.hover) out["hover"] = false;
        out["eyeGaze"] = info.eyeGaze;
        if (!info.eyeGazeProblem.empty()) out["eyeGazeProblem"] = info.eyeGazeProblem;
        if (!info.inputProblem.empty()) out["inputProblem"] = info.inputProblem;
        performance_json(info, out);
        out["timing"] = timing_.describe();
    }
    if (simulated_) {
        out["eyeGaze"] = eyeGaze_;  // as with a real headset: asked for, and this one grants it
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
    out.position.y += settings.heightOffset;
    return out;
}

namespace {

// The local position and rotation that put `entity`, somewhere below `origin`, at a pose of tracking space. Entities
// between the two (a seat, a rig) keep their places: the entity takes what is left. `late`: with their drawn poses.
void local_pose(const World& world, Entity origin, Entity entity, Vec3& position, Quat& orientation, bool late) {
    std::vector<Entity> between;
    for (Entity p = world.parent(entity); p != kNullEntity && p != origin; p = world.parent(p)) between.push_back(p);
    for (auto it = between.rbegin(); it != between.rend(); ++it) {
        const Transform* t = world.get<Transform>(*it);
        if (!t) continue;
        Vec3 at = t->position, turned = t->rotation;
        if (late) world.drawn_pose(*it, at, turned);
        const Quat turn = Quat::from_euler_deg(turned);
        const Vec3 moved = turn.conjugate().rotate(position - at);
        const float scale = t->scale.x != 0 ? t->scale.x : 1.0f;
        position = moved * (1.0f / scale);
        orientation = turn.conjugate() * orientation;
    }
}

// Metres added to every pose's height: a runtime without a floor still shows a standing game from standing height.
float missing_floor(const XROrigin& origin, const xr::Tracking& tracking) {
    return (origin.space != XrSpace::Local && !tracking.floorOrigin ? origin.heightWithoutFloor : 0.0f) +
           origin.heightOffset;
}

bool below(const World& world, Entity e, Entity ancestor) {
    for (Entity p = world.parent(e); p != kNullEntity; p = world.parent(p))
        if (p == ancestor) return true;
    return false;
}

// The local Transform values of the head camera for a head pose.
void head_local(const World& world, Entity origin, Entity head, const xr::Tracking& tracking, const xr::Pose& pose,
                Vec3& position, Vec3& rotation, bool late) {
    const XROrigin& xrOrigin = *world.get<XROrigin>(origin);
    xr::Tracking at = tracking;
    at.head = pose;
    const xr::Pose placed = xr_origin_pose(xrOrigin, at);
    position = placed.position;
    Quat orientation = placed.orientation;
    local_pose(world, origin, head, position, orientation, late);
    rotation = normalize(orientation).to_euler_deg();
}

// The XRTracked and XRHand entities below `origin`, the ones higher in the tree first. `anyones`: also those another
// machine of a session drives.
std::vector<Entity> tracked_below(const World& world, Entity origin, bool anyones = false) {
    std::vector<std::pair<int, Entity>> found;
    std::vector<Entity> with = world.entities_with<XRTracked>();
    for (Entity e : world.entities_with<XRHand>())
        if (!world.get<XRTracked>(e)) with.push_back(e);
    for (Entity e : with) {
        int depth = 0;
        bool under = false;
        for (Entity p = world.parent(e); p != kNullEntity; p = world.parent(p), ++depth) under = under || p == origin;
        if (under && (anyones || !network_elsewhere(world, e))) found.emplace_back(depth, e);
    }
    std::sort(found.begin(), found.end(), [](const auto& a, const auto& b) {
        return a.first != b.first ? a.first < b.first : a.second.bits() < b.second.bits();
    });
    std::vector<Entity> out;
    for (const auto& [depth, e] : found) out.push_back(e);
    return out;
}

// Where an entity below the origin goes, in tracking space, and what it does while that is not known. A XRHand stands
// at its wrist (`joints` gets the hand it shows).
bool followed_pose(const World& world, Entity e, const xr::Tracking& tracking, xr::Pose& pose, XrWhenLost& whenLost,
                   xr::HandJoints& joints) {
    if (const XRHand* hand = world.get<XRHand>(e)) {
        whenLost = hand->whenLost;
        if (!xr_hand_joints(tracking, *hand, joints)) return false;
        const xr::Joint& wrist = joints.joints[1];
        pose = {wrist.position, wrist.orientation, true, true, true};
        return true;
    }
    const XRTracked& tracked = *world.get<XRTracked>(e);
    whenLost = tracked.whenLost;
    return xr_tracked_pose(tracking, tracked.track, tracked.pose, pose);
}

// What was switched off for lack of a pose and is no longer below the origin comes back: nothing would look at it again.
void give_back_strays(World& world, Entity origin) {
    const World& read = world;
    std::vector<Entity> with = read.entities_with<XRTracked>();
    for (Entity e : read.entities_with<XRHand>()) with.push_back(e);
    for (Entity e : with)  // another player's rig says for itself what is lost (xr_write_rig)
        if (xr_hid(read, e) && !network_elsewhere(read, e) && (origin == kNullEntity || !below(read, e, origin)))
            xr_give_back(world, e);
}

// Shows, hides and notes what an entity that follows something is, now that its pose is `known` or not. True: it was
// switched.
void show_followed(World& world, Entity e, bool known, XrWhenLost whenLost) {
    const World& read = world;
    const XRTracked* followed = read.get<XRTracked>(e);
    const XRHand* drawn = read.get<XRHand>(e);
    const bool placed = (followed && followed->placed) || (drawn && drawn->placed);
    const bool hidden = xr_hid(read, e);
    const auto note = [&world, e](bool placedNow, bool hiddenNow) {
        if (XRTracked* t = world.get<XRTracked>(e)) t->placed = placedNow, t->hiddenByXr = hiddenNow;
        if (XRHand* h = world.get<XRHand>(e)) h->placed = placedNow, h->hiddenByXr = hiddenNow;
    };
    // Only what this switched off comes back: an entity the game switched off stays off (World::set_active).
    if (known && hidden) {
        world.unedited([&] { world.set_active(e, true); });
        note(true, false);
    } else if (!known && whenLost == XrWhenLost::Hide && read.info(e).active) {
        world.unedited([&] { world.set_active(e, false); });
        note(false, true);
    } else if (placed != known) {
        note(known, hidden);
    }
}

int rig_role(const World& world, Entity e) {
    if (const XRHand* hand = world.get<XRHand>(e)) return 13 + (hand->hand == XrSide::Left ? 0 : 1);
    const XRTracked& tracked = *world.get<XRTracked>(e);
    return 1 + std::clamp(static_cast<int>(tracked.track), 0, 2) * 4 + std::clamp(static_cast<int>(tracked.pose), 0, 3);
}

bool same(const Vec3& a, const Vec3& b) { return a.x == b.x && a.y == b.y && a.z == b.z; }

// Writes only a change, so an entity held still is not marked as edited every step.
void write_pose(World& world, Entity e, const Vec3& position, const Vec3& rotation) {
    const Transform* current = std::as_const(world).get<Transform>(e);
    if (!current || (same(current->position, position) && same(current->rotation, rotation))) return;
    Transform* written = world.get<Transform>(e);
    written->position = position;
    written->rotation = rotation;
}

}  // namespace

Mat4 XrPlay::tracking_to_origin(const XROrigin& origin) const {
    return Mat4::translate(Vec3{0, missing_floor(origin, tracking_), 0}) *
           Mat4::from_quat(Quat::from_euler_deg({0, -heading_, 0})) *
           Mat4::translate(Vec3{-centre_.x, -centre_.y, -centre_.z});
}

bool xr_tracked_pose(const xr::Tracking& tracking, XrTrack track, XrPoint point, xr::Pose& out) {
    if (track == XrTrack::Gaze) {
        out = tracking.gaze;
    } else {
        const xr::HandState& hand = tracking.hands[track == XrTrack::LeftHand ? 0 : 1];
        if (hand.source == xr::HandSource::None) return false;
        const bool joints = hand.joints.active;
        switch (point) {
            case XrPoint::Grip: out = hand.grip.pose; break;
            case XrPoint::Aim: out = hand.aim.pose; break;
            case XrPoint::Palm:
                if (joints) {
                    const xr::Joint& palm = hand.joints.joints[0];
                    out = {palm.position, palm.orientation, true, true, true};
                } else {
                    out = hand.grip.pose;
                }
                break;
            case XrPoint::Poke:
                // A system's pinch aims from the eyes: without joints the fingers are where the grip is.
                out = joints                                 ? xr::hand_poke(hand.joints)
                      : (hand.pinch & xr::kPinchSystem) != 0 ? hand.grip.pose
                                                             : hand.aim.pose;
                break;
        }
    }
    return out.positionValid && out.orientationValid;
}

Mat4 xr_world_from_tracking(const World& world, const xr::Tracking& tracking) {
    const Entity origin = xr_active_origin(world);
    if (origin == kNullEntity) return Mat4::identity();
    return xr_tracking_to_world(world, origin, tracking.floorOrigin);
}

void xr_apply_head(World& world, const xr::Tracking& tracking) {
    if (tracking.state == xr::SessionState::Off || !tracking.head.orientationValid) return;
    const Entity origin = xr_active_origin(world);
    const Entity head = xr_head_camera(world, origin);
    if (head == kNullEntity) return;
    Vec3 position, rotation;
    head_local(world, origin, head, tracking, tracking.head, position, rotation, false);
    write_pose(world, head, position, rotation);
}

void xr_give_back(World& world, Entity e) {
    if (!xr_hid(world, e)) return;
    world.unedited([&] { world.set_active(e, true); });  // forgets who switched it off
    if (XRTracked* t = world.get<XRTracked>(e)) t->placed = false;
    if (XRHand* h = world.get<XRHand>(e)) h->placed = false;
}

void xr_apply_tracked(World& world, const xr::Tracking& tracking) {
    const World& read = world;
    if (!read.any<XRTracked>() && !read.any<XRHand>()) return;
    const Entity origin = xr_active_origin(world);
    give_back_strays(world, origin);
    if (origin == kNullEntity) return;
    const bool off = tracking.state == xr::SessionState::Off;
    const float up = missing_floor(*read.get<XROrigin>(origin), tracking);
    for (Entity e : tracked_below(read, origin)) {
        const XRTracked* followed = read.get<XRTracked>(e);
        const XRHand* drawn = read.get<XRHand>(e);
        const bool placed = (followed && followed->placed) || (drawn && drawn->placed);
        // A session that ended takes every pose with it, once. A game that never had a headset loses nothing.
        if (off && !placed) continue;
        xr::Pose pose;
        XrWhenLost whenLost = XrWhenLost::Hold;
        xr::HandJoints joints;
        const bool known = followed_pose(read, e, tracking, pose, whenLost, joints);
        show_followed(world, e, known, whenLost);
        if (!known) continue;
        Vec3 position = pose.position + Vec3{0, up, 0};
        Quat orientation = pose.orientation;
        local_pose(read, origin, e, position, orientation, false);
        write_pose(world, e, position, normalize(orientation).to_euler_deg());
        if (read.get<XRHand>(e) && !read.get<Animator>(e)) xr_shape_hand(world, e, joints);
    }
}

XrRigPose xr_read_rig(const World& world, Entity origin) {
    XrRigPose out;
    const Mat4 into = world.world_matrix(origin).inverse();
    const Quat turn = xrkit::world_rotation(world, origin).conjugate();
    const auto put = [&](int role, Entity e, bool known) {
        const std::size_t i = static_cast<std::size_t>(role);
        const auto bit = static_cast<std::uint16_t>(1u << role);
        out.present |= bit;
        if (!known) return;
        out.known |= bit;
        out.position[i] = into.transform_point(world.world_position(e));
        out.rotation[i] = normalize(turn * xrkit::world_rotation(world, e));
    };
    const Entity head = xr_head_camera(world, origin);
    if (head != kNullEntity) put(0, head, true);
    for (const Entity e : tracked_below(world, origin, true)) {
        const XRTracked* followed = world.get<XRTracked>(e);
        const XRHand* drawn = world.get<XRHand>(e);
        put(rig_role(world, e), e, drawn ? drawn->placed : followed && followed->placed);
    }
    return out;
}

void xr_write_rig(World& world, Entity origin, const XrRigPose& pose) {
    const World& read = world;
    const auto put = [&](int role, Entity e) {
        const std::size_t i = static_cast<std::size_t>(role);
        Vec3 position = pose.position[i];
        Quat orientation = pose.rotation[i];
        local_pose(read, origin, e, position, orientation, false);
        write_pose(world, e, position, normalize(orientation).to_euler_deg());
    };
    const Entity head = xr_head_camera(read, origin);
    if (head != kNullEntity && (pose.known & 1u) != 0) put(0, head);
    for (const Entity e : tracked_below(read, origin, true)) {
        const int role = rig_role(read, e);
        if ((pose.present & (1u << role)) == 0) continue;
        const bool known = (pose.known & (1u << role)) != 0;
        const XRHand* drawn = read.get<XRHand>(e);
        show_followed(world, e, known, drawn ? drawn->whenLost : read.get<XRTracked>(e)->whenLost);
        if (!known) continue;
        put(role, e);
        // The fingers of another player are not sent: a hand of capsules is shown open.
        if (drawn && !read.get<Animator>(e) && drawn->laid.empty()) {
            const xr::Hand side = drawn->hand == XrSide::Left ? xr::Hand::Left : xr::Hand::Right;
            xr_shape_hand(world, e, xr::make_hand(side, {{}, {}, true, true, true}, xr::Gesture::Open, 0));
        }
    }
}

bool xr_rig_part(const World& world, Entity origin, Entity e) {
    if (!world.alive(e) || !below(world, e, origin)) return false;
    return world.get<XRTracked>(e) || world.get<XRHand>(e) || xr_head_camera(world, origin) == e;
}

void xr_draw_late(World& world, const xr::Tracking& tracking, const xr::FrameData* frame) {
    world.clear_drawn_poses();
    if (!frame || tracking.state == xr::SessionState::Off) return;
    const Entity origin = xr_active_origin(world);
    if (origin == kNullEntity) return;
    const World& read = world;
    const Entity head = xr_head_camera(read, origin);
    if (head != kNullEntity && frame->head.orientationValid && below(read, head, origin)) {
        Vec3 position, rotation;
        head_local(read, origin, head, tracking, frame->head, position, rotation, true);
        world.set_drawn_pose(head, position, rotation);
    }
    if (!read.any<XRTracked>() && !read.any<XRHand>()) return;
    const float up = missing_floor(*read.get<XROrigin>(origin), tracking);
    for (Entity e : tracked_below(read, origin)) {
        xr::Pose pose;
        XrWhenLost whenLost = XrWhenLost::Hold;
        xr::HandJoints joints;
        if (!followed_pose(read, e, tracking, pose, whenLost, joints)) continue;
        Vec3 position = pose.position + Vec3{0, up, 0};
        Quat orientation = pose.orientation;
        local_pose(read, origin, e, position, orientation, true);
        world.set_drawn_pose(e, position, normalize(orientation).to_euler_deg());
    }
}

Result<void> Engine::Impl::xr_start(bool waitForClick) {
    // What the headset writes into the world is this machine's alone, and a match must be the same on every one.
    if (netSession && netSession->in_match())
        return Error{"a rollback or lockstep match has no headset: heads and hands are not among its players' inputs",
                     "Call net.leave first, or play with mode \"replicate\" (docs/XR.md, \"Multiplayer\")."};
    if (xrPlay) {
        const xr::SessionState state = xrPlay->state();
        if (xrPlay->asking()) return {};  // the player is answering the browser
        if (xrPlay->waiting()) {
            xrPlay.reset();  // asked again, perhaps inside a click of the player's: the browser is asked again
        } else {
            if (!xrPlay->stopping() && state != xr::SessionState::Lost && state != xr::SessionState::Error) return {};
            xrPlay.reset();       // ending, or the runtime went away: start again
            xrOffPending = true;  // the game hears that the old one ended, even if the new one does not start
        }
    }
    xr::SessionOptions options = xr_session_options();
    options.page.buttonOnly = waitForClick;
    if (renderer && xrImagesApi) {
        if (!xrGraphics) xrGraphics = render::make_xr_graphics(*xrImagesApi);
        xrGraphics->attach(renderer.get());
        xrGraphics->set_first_size_scale(project.xr.renderScale);
        options.graphics = xrGraphics;
        options.prepared = std::move(xrPrepared);
    }
    xrPrepared.reset();
    auto play = std::make_unique<XrPlay>();
    play->set_hands_as_controllers(project.xr.handsAsControllers);
    play->set_eye_gaze(project.xr.eyeGaze);
    play->set_render_scale(project.xr.renderScale);
    if (Result<void> started = play->start(options, windowed && !cfg.editorMode); !started) {
        xr_after_runtime();  // the session this one replaced no longer paces the window
        return started.error();
    }
    xrPlay = std::move(play);
    xr_after_runtime();
    return {};
}

std::optional<render::XrApi> Engine::Impl::xr_images_for(GpuBackend backend) const {
#if defined(__EMSCRIPTEN__)
    (void)backend;
    return std::nullopt;  // a browser's headset is drawn into its own framebuffer
#else
    if (xr::web::page()) return std::nullopt;  // the same, in the tests' page
    if (cfg.xrImagesApi) return cfg.xrImagesApi;
    if (!windowed || cfg.editorMode) return std::nullopt;
    return render::xr_api_of(backend);
#endif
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
    options.eyeGaze = project.xr.eyeGaze;
    options.room = project.xr.room;
    options.anchors = project.xr.anchors;
    options.depth = project.xr.depth;
    options.light = project.xr.light;
    options.refreshRate = static_cast<float>(project.xr.refreshRate);
    options.cpuLevel = project.xr.cpuLevel;
    options.gpuLevel = project.xr.gpuLevel;
    if (xr::web::page()) {
        const WebXrRules rules = web_xr_rules(project.raw);
        options.page.augmented = rules.augmented;
        options.page.buttonText = xr_button_text();
        options.page.buttonColor = rules.buttonColor;
        options.page.buttonBackground = rules.buttonBackground;
        options.page.buttonCentre = rules.buttonCentre;
        options.page.framebufferScale = rules.framebufferScale;
        options.page.foveation = rules.foveation;
        // The browser asks the player for the hands, so only a game that reads them does.
        options.handTracking = project.xr.handsAsControllers || !world.entities_with<XRHand>().empty();
    }
    return options;
}

std::string Engine::Impl::xr_button_text() const {
    const WebXrRules rules = web_xr_rules(project.raw);
    if (!rules.buttonKey.empty())
        if (std::optional<std::string> translated = i18n.translate(rules.buttonKey)) return *translated;
    if (!rules.buttonText.empty()) return rules.buttonText;
    return rules.augmented ? "Enter AR" : "Enter VR";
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
    // Android: the loop and the flat window are sokol_app's, and a session needs other things of them.
    const bool held = app_set_headset_frames(!xrPlay || xrPlay->simulated() ? HeadsetFrames::Off
                                             : paced                        ? HeadsetFrames::Pacing
                                                                            : HeadsetFrames::Waiting);
    if (renderer) renderer->set_window_held(held);
}

void Engine::Impl::xr_frame_begin(double dt, int fixedSteps) {
    if (xrStartPending) {
        xrStartPending = false;
        const bool cameBack =
            std::exchange(xrReturnButton, false);  // the player left a session: only the button is wanted
        if (Result<void> started = xr_start(cameBack); !started) {
            if (project.xr.start == "required" && !cameBack) {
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
    if (xrPlay->waiting()) xrPlay->relabel(xr_button_text());
    if (xrPlay->done()) {
        // A browser's headset the player left: the page's button comes back in a game that starts there by itself.
        if (xrPlay->closed_by_runtime() && project.xr.start != "off" && xr::web::page())
            xrReturnButton = xrStartPending = true;
        xrPlay.reset();
    }
    xr_after_runtime();
}

void Engine::Impl::xr_leave_page() {
    if (xrPlay && !xrPlay->stopping() && xr::web::page()) xrPlay->stop();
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
    // Lost and Error end the session by themselves: nothing would ever give the time back. A match's clock runs on every
    // machine: this one's headset being taken off does not stop it.
    const bool match = netSession && netSession->match_running();
    scripts.set_xr_hold(!match && project.xr.pauseUnfocused && state != xr::SessionState::Off &&
                        state != xr::SessionState::Focused && state != xr::SessionState::Lost &&
                        state != xr::SessionState::Error);
}

}  // namespace fa
