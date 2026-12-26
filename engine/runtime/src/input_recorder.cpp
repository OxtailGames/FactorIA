#include "fa/runtime/input_recorder.h"

#include <algorithm>
#include <cmath>
#include <initializer_list>

#include "fa/platform/xr_hands.h"
#include "fa/platform/xr_types.h"

namespace fa {

namespace {

constexpr double kXrFar = 100000.0;  // metres: no tracked pose is farther from its origin

// `count` finite numbers within +-kXrFar, in `json[key]`; a missing key leaves `out` as it was.
bool xr_numbers(const Json& json, const char* key, float* out, std::size_t count, std::string& error) {
    auto it = json.find(key);
    if (it == json.end()) return true;
    bool ok = it->is_array() && it->size() == count;
    for (std::size_t i = 0; ok && i < count; ++i) {
        const Json& n = (*it)[i];
        const double v = n.is_number() ? n.get<double>() : 0.0;
        ok = n.is_number() && v >= -kXrFar && v <= kXrFar;  // false for NaN
        if (ok) out[i] = static_cast<float>(v);
    }
    if (!ok) error = std::string("'xr.") + key + "' must be " + std::to_string(count) + " numbers";
    return ok;
}

bool xr_flag(const Json& json, const char* key, bool& out, std::string& error) {
    auto it = json.find(key);
    if (it == json.end()) return true;
    if (!it->is_boolean()) {
        error = std::string("'xr.") + key + "' must be true or false";
        return false;
    }
    out = it->get<bool>();
    return true;
}

// A float as the shortest JSON number that reads back as the same float, where five decimals are enough for it.
double short_number(float value) {
    const double rounded = std::round(static_cast<double>(value) * 1e5) / 1e5;
    return static_cast<float>(rounded) == value ? rounded : static_cast<double>(value);
}

Json short_array(std::initializer_list<float> values) {
    Json out = Json::array();
    for (float v : values) out.push_back(short_number(v));
    return out;
}

Json moving_json(const xr::MovingPose& m) {
    Json out = Json::object();
    const Vec3 p = m.pose.position;
    const Quat q = m.pose.orientation;
    if (m.pose.positionValid) out["position"] = short_array({p.x, p.y, p.z});
    if (m.pose.orientationValid) out["orientation"] = short_array({q.x, q.y, q.z, q.w});
    if (m.velocityValid) out["velocity"] = short_array({m.velocity.x, m.velocity.y, m.velocity.z});
    if (m.angularValid)
        out["angularVelocity"] = short_array({m.angularVelocity.x, m.angularVelocity.y, m.angularVelocity.z});
    if (m.pose.tracked) out["tracked"] = true;
    return out;
}

bool moving_from_json(const Json& json, const char* key, xr::MovingPose& out, std::string& error) {
    auto it = json.find(key);
    if (it == json.end()) return true;
    if (!it->is_object()) {
        error = std::string("'xr.hands.") + key + "' must be an object";
        return false;
    }
    float p[3] = {0, 0, 0}, q[4] = {0, 0, 0, 1}, v[3] = {0, 0, 0}, w[3] = {0, 0, 0};
    if (!xr_numbers(*it, "position", p, 3, error) || !xr_numbers(*it, "orientation", q, 4, error) ||
        !xr_numbers(*it, "velocity", v, 3, error) || !xr_numbers(*it, "angularVelocity", w, 3, error) ||
        !xr_flag(*it, "tracked", out.pose.tracked, error))
        return false;
    out.pose.positionValid = it->contains("position");
    out.pose.orientationValid = it->contains("orientation");
    if (out.pose.positionValid) out.pose.position = {p[0], p[1], p[2]};
    if (out.pose.orientationValid) {
        out.pose.orientation = {q[0], q[1], q[2], q[3]};
        const float length = dot(out.pose.orientation, out.pose.orientation);
        if (!(length > 0.81f && length < 1.21f)) {
            error = std::string("'xr.hands.") + key + ".orientation' must be a quaternion of length 1";
            return false;
        }
    }
    out.velocityValid = it->contains("velocity");
    out.angularValid = it->contains("angularVelocity");
    out.velocity = {v[0], v[1], v[2]};
    out.angularVelocity = {w[0], w[1], w[2]};
    return true;
}

// One hand whole, but for the radii of its joints when they are those of `before`: a hand does not change its size.
Json hand_json(const xr::HandState& hand, const xr::HandState& before) {
    Json out = Json::object({{"source", std::string(xr::to_string(hand.source))}});
    if ((hand.pinch & xr::kPinchSystem) != 0)
        out["systemPinch"] = {{"held", (hand.pinch & xr::kPinchHeld) != 0}, {"ray", (hand.pinch & xr::kPinchRay) != 0}};
    const xr::ControllerState& c = hand.controls;
    if (c.buttons != 0) {
        Json names = Json::array();
        for (int b = 0; b < static_cast<int>(xr::Button::Count); ++b)
            if (c.down(static_cast<xr::Button>(b)))
                names.push_back(std::string(xr::to_string(static_cast<xr::Button>(b))));
        out["buttons"] = names;
    }
    if (c.trigger != 0.0f) out["trigger"] = short_number(c.trigger);
    if (c.grip != 0.0f) out["grip"] = short_number(c.grip);
    if (c.stick.x != 0.0f || c.stick.y != 0.0f) out["stick"] = short_array({c.stick.x, c.stick.y});
    if (c.pad.x != 0.0f || c.pad.y != 0.0f) out["pad"] = short_array({c.pad.x, c.pad.y});
    if (Json grip = moving_json(hand.grip); !grip.empty()) out["gripPose"] = grip;
    if (Json aim = moving_json(hand.aim); !aim.empty()) out["aimPose"] = aim;
    if (hand.joints.active) {
        out["joints"] = xr::encode_joints(hand.joints);
        const std::string radii = xr::encode_radii(hand.joints);
        if (!before.joints.active || xr::encode_radii(before.joints) != radii) out["radii"] = radii;
    }
    return out;
}

// `out` holds the hand before the entry: the radii stay unless the entry has them.
bool hand_from_json(const Json& json, xr::HandState& out, std::string& error) {
    if (!json.is_object()) {
        error = "'xr.hands.left' and 'right' must be objects like {\"source\": \"controller\", \"trigger\": 1}";
        return false;
    }
    xr::HandState hand;
    auto source = json.find("source");
    if (source == json.end() || !source->is_string() ||
        !xr::hand_source_from_string(source->get<std::string>(), hand.source)) {
        error = "'xr.hands.source' must be none, controller or hand";
        return false;
    }
    if (auto it = json.find("systemPinch"); it != json.end()) {
        const auto held = it->is_object() ? it->find("held") : it->end();
        const auto ray = it->is_object() ? it->find("ray") : it->end();
        if (!it->is_object() || held == it->end() || !held->is_boolean() || ray == it->end() || !ray->is_boolean()) {
            error = "'xr.hands.systemPinch' must be {\"held\": bool, \"ray\": bool} (absent: the joints say)";
            return false;
        }
        hand.pinch = static_cast<u8>(xr::kPinchSystem | (held->get<bool>() ? xr::kPinchHeld : 0) |
                                     (ray->get<bool>() ? xr::kPinchRay : 0));
    }
    if (auto it = json.find("buttons"); it != json.end()) {
        bool ok = it->is_array() && it->size() <= static_cast<std::size_t>(xr::Button::Count);
        for (std::size_t i = 0; ok && i < it->size(); ++i) {
            ok = false;
            for (int b = 0; (*it)[i].is_string() && b < static_cast<int>(xr::Button::Count); ++b)
                if ((*it)[i].get<std::string>() == xr::to_string(static_cast<xr::Button>(b))) {
                    hand.controls.buttons |= xr::button_bit(static_cast<xr::Button>(b));
                    ok = true;
                }
        }
        if (!ok) {
            error = "'xr.hands.buttons' must be a list of button names like \"primary\"";
            return false;
        }
    }
    for (auto [key, value] : {std::pair{"trigger", &hand.controls.trigger}, std::pair{"grip", &hand.controls.grip}}) {
        auto it = json.find(key);
        if (it == json.end()) continue;
        const double v = it->is_number() ? it->get<double>() : -1.0;
        if (!(v >= 0.0 && v <= 1.0)) {
            error = std::string("'xr.hands.") + key + "' must be from 0 to 1";
            return false;
        }
        *value = static_cast<float>(v);
    }
    float stick[2] = {0, 0}, pad[2] = {0, 0};
    if (!xr_numbers(json, "stick", stick, 2, error) || !xr_numbers(json, "pad", pad, 2, error)) return false;
    hand.controls.stick = {stick[0], stick[1]};
    hand.controls.pad = {pad[0], pad[1]};
    if (!moving_from_json(json, "gripPose", hand.grip, error) || !moving_from_json(json, "aimPose", hand.aim, error))
        return false;
    if (auto it = json.find("joints"); it != json.end()) {
        if (out.joints.active) hand.joints = out.joints;
        if (!it->is_string() || !xr::decode_joints(it->get<std::string>(), hand.joints)) {
            error = "'xr.hands.joints' is not the joints of a hand as a recording writes them";
            return false;
        }
        if (auto radii = json.find("radii");
            radii != json.end() && (!radii->is_string() || !xr::decode_radii(radii->get<std::string>(), hand.joints))) {
            error = "'xr.hands.radii' is not the radii of a hand as a recording writes them";
            return false;
        }
    }
    out = hand;
    return true;
}

}  // namespace

bool replay_has_xr(const Json& frames) {
    if (!frames.is_object()) return false;
    for (const Json& entry : frames)
        if (entry.is_object() && (entry.contains("xr") || entry.contains("room"))) return true;
    return false;
}

bool replay_has_real_world(const Json& frames) {
    if (!frames.is_object()) return false;
    for (const Json& entry : frames)
        if (entry.is_object() && (entry.contains("room") || entry.contains("anchors"))) return true;
    return false;
}

Json xr_tracking_to_json(const xr::Tracking& t, const xr::Tracking& before) {
    const Vec3 p = t.head.position;
    const Quat q = t.head.orientation;
    Json out = Json::object({{"state", std::string(xr::to_string(t.state))},
                             {"floor", t.floorOrigin},
                             {"closed", t.closedByRuntime},
                             {"head", Json::object({{"position", short_array({p.x, p.y, p.z})},
                                                    {"orientation", short_array({q.x, q.y, q.z, q.w})},
                                                    {"positionValid", t.head.positionValid},
                                                    {"orientationValid", t.head.orientationValid},
                                                    {"tracked", t.head.tracked}})},
                             {"room", short_array({t.boundsWidth, t.boundsDepth})},
                             {"recentred", t.recentred}});
    for (std::size_t n = 0; n < t.access.size(); ++n)
        if (t.access[n] != xr::Access::NotAsked)
            out["access"][std::string(xr::to_string(static_cast<xr::Need>(n)))] =
                std::string(xr::to_string(t.access[n]));
    // The hands that are not as they were. Never the gaze: where a player looks is personal data.
    for (std::size_t h = 0; h < t.hands.size(); ++h)
        if (!(t.hands[h] == before.hands[h]))
            out["hands"][std::string(xr::to_string(static_cast<xr::Hand>(h)))] = hand_json(t.hands[h], before.hands[h]);
    return out;
}

bool xr_tracking_from_json(const Json& json, xr::Tracking& out, std::string& error) {
    xr::Tracking t;
    t.hands = out.hands;  // a hand the entry does not name is as it was
    if (!json.is_object()) {
        error = "'xr' must be an object like {\"state\": \"focused\", \"head\": {\"position\": [0, 1.7, 0]}}";
        return false;
    }
    auto state = json.find("state");
    if (state == json.end() || !state->is_string() ||
        !xr::session_state_from_string(state->get<std::string>(), t.state)) {
        error = "'xr.state' must be off, waiting, visible, focused, stopping, lost or error";
        return false;
    }
    if (!xr_flag(json, "floor", t.floorOrigin, error) || !xr_flag(json, "closed", t.closedByRuntime, error))
        return false;
    if (auto head = json.find("head"); head != json.end()) {
        if (!head->is_object()) {
            error = "'xr.head' must be an object";
            return false;
        }
        float p[3] = {0, 0, 0}, q[4] = {0, 0, 0, 1};
        if (!xr_numbers(*head, "position", p, 3, error) || !xr_numbers(*head, "orientation", q, 4, error)) return false;
        t.head.position = {p[0], p[1], p[2]};
        t.head.orientation = {q[0], q[1], q[2], q[3]};
        const float length = dot(t.head.orientation, t.head.orientation);
        if (!(length > 0.81f && length < 1.21f)) {
            error = "'xr.head.orientation' must be a quaternion [x, y, z, w] of length 1";
            return false;
        }
        t.head.positionValid = head->contains("position");
        t.head.orientationValid = head->contains("orientation");
        t.head.tracked = t.head.positionValid && t.head.orientationValid;
        if (!xr_flag(*head, "positionValid", t.head.positionValid, error) ||
            !xr_flag(*head, "orientationValid", t.head.orientationValid, error) ||
            !xr_flag(*head, "tracked", t.head.tracked, error))
            return false;
    }
    float room[2] = {0, 0};
    if (!xr_numbers(json, "room", room, 2, error)) return false;
    t.boundsWidth = std::max(room[0], 0.0f);
    t.boundsDepth = std::max(room[1], 0.0f);
    if (auto it = json.find("recentred"); it != json.end()) {
        const double v = it->is_number() ? it->get<double>() : -1.0;
        if (!(v >= 0.0 && v <= 1.0e9)) {
            error = "'xr.recentred' must be a count";
            return false;
        }
        t.recentred = static_cast<u32>(v);
    }
    if (auto access = json.find("access"); access != json.end()) {
        bool known = access->is_object();
        for (auto it = access->begin(); known && it != access->end(); ++it) {
            xr::Need need{};
            known = xr::need_from_string(it.key(), need) && it->is_string() &&
                    xr::access_from_string(it->get<std::string>(), t.access[static_cast<std::size_t>(need)]);
        }
        if (!known) {
            error = "'xr.access' must be {\"room\", \"anchors\"}, each asking, granted, refused or unavailable";
            return false;
        }
    }
    if (auto hands = json.find("hands"); hands != json.end()) {
        if (!hands->is_object()) {
            error = "'xr.hands' must be an object with 'left' and 'right'";
            return false;
        }
        for (std::size_t h = 0; h < t.hands.size(); ++h) {
            auto it = hands->find(std::string(xr::to_string(static_cast<xr::Hand>(h))));
            if (it != hands->end() && !hand_from_json(*it, t.hands[h], error)) return false;
        }
    }
    out = t;
    return true;
}

void InputRecorder::start(std::uint64_t startFrame) {
    active_ = true;
    start_ = startFrame;
    frames_ = Json::object();
    timing_ = Json::array();
    date_.clear();
    time_.clear();
    utcOffsetMinutes_ = 0;
    keys_.clear();
    buttons_.clear();
    fingers_.clear();
    actions_.clear();
    pads_ = {};
    xrLast_ = {};
    roomBase_.reset();
    roomFrame_ = ~std::uint64_t{0};
}

const char* InputRecorder::button_name(MouseButton b) {
    return b == MouseButton::Left ? "left" : b == MouseButton::Right ? "right" : "middle";
}

Json& InputRecorder::entry(std::uint64_t frame) {
    return frames_[std::to_string(frame >= start_ ? frame - start_ : 0)];
}

void InputRecorder::key(std::uint64_t frame, Key k, bool down) {
    if (k == Key::Unknown) return;
    if (down)
        keys_.insert(k);
    else
        keys_.erase(k);
    entry(frame)["keys"][key_name(k)] = down;
}

void InputRecorder::mouse_position(std::uint64_t frame, Vec2 p) {
    entry(frame)["mouse"]["position"] = Json::array({p.x, p.y});
}

void InputRecorder::mouse_button(std::uint64_t frame, MouseButton b, bool down) {
    if (down)
        buttons_.insert(b);
    else
        buttons_.erase(b);
    entry(frame)["mouse"][button_name(b)] = down;
}

void InputRecorder::pad_event(std::uint64_t frame, int index, const char* group, const char* name, Json value) {
    Json& list = entry(frame)["gamepad"];
    if (!list.is_array()) list = Json::array();
    const bool mergeable = std::string(group) != "connected";
    if (mergeable && !list.empty()) {
        Json& last = list.back();
        if (last["index"] == index && !last.contains("connected") &&
            !(last.contains(group) && last[group].contains(name))) {
            last[group][name] = std::move(value);
            return;
        }
    }
    Json e = Json::object({{"index", index}});
    if (mergeable)
        e[group][name] = std::move(value);
    else
        e[group] = std::move(value);
    list.push_back(std::move(e));
}

void InputRecorder::gamepad_connected(std::uint64_t frame, int index, bool connected) {
    if (index < 0 || index >= kMaxGamepads) return;
    Pad& p = pads_[std::size_t(index)];
    if (p.connected == connected) return;
    p = Pad{};
    p.connected = connected;
    pad_event(frame, index, "connected", "", connected);
}

void InputRecorder::gamepad_button(std::uint64_t frame, int index, GamepadButton b, bool down) {
    if (index < 0 || index >= kMaxGamepads || std::size_t(b) >= std::size_t(GamepadButton::Count)) return;
    Pad& p = pads_[std::size_t(index)];
    if (p.buttons[std::size_t(b)] == down && p.connected) return;
    p.connected = true;
    p.buttons[std::size_t(b)] = down;
    pad_event(frame, index, "buttons", gamepad_button_name(b), down);
}

void InputRecorder::gamepad_axis(std::uint64_t frame, int index, GamepadAxis a, float value) {
    if (index < 0 || index >= kMaxGamepads || std::size_t(a) >= std::size_t(GamepadAxis::Count)) return;
    if (!(value == value)) value = 0.0f;
    Pad& p = pads_[std::size_t(index)];
    if (p.axes[std::size_t(a)] == value && p.connected) return;
    p.connected = true;
    p.axes[std::size_t(a)] = value;
    pad_event(frame, index, "axes", gamepad_axis_name(a), value);
}

void InputRecorder::touch_begin(std::uint64_t frame, std::uint64_t id, Vec2 p) {
    fingers_.insert(id);
    Json& list = entry(frame)["touch"];
    if (!list.is_array()) list = Json::array();
    list.push_back(Json::object({{"id", id}, {"position", Json::array({p.x, p.y})}, {"down", true}}));
}

void InputRecorder::touch_move(std::uint64_t frame, std::uint64_t id, Vec2 p) {
    if (!fingers_.count(id))
        return;                 // a move of a finger nobody put down does nothing: it must not begin one in the replay
    touch_begin(frame, id, p);  // "down" on a known id moves it
}

void InputRecorder::touch_end(std::uint64_t frame, std::uint64_t id) {
    if (!fingers_.erase(id)) return;
    Json& list = entry(frame)["touch"];
    if (!list.is_array()) list = Json::array();
    list.push_back(Json::object({{"id", id}, {"down", false}}));
}

void InputRecorder::back(std::uint64_t frame) { entry(frame)["back"] = true; }

void InputRecorder::action(std::uint64_t frame, const std::string& name, bool down) {
    if (down)
        actions_.insert(name);
    else
        actions_.erase(name);
    entry(frame)["actions"][name] = down;
}

void InputRecorder::clipboard(std::uint64_t frame, const std::string& text) {
    Json& e = entry(frame);
    if (!e.contains("clipboard")) e["clipboard"] = text;
}

void InputRecorder::http(std::uint64_t frame, const Json& answer) {
    Json& list = entry(frame)["http"];
    if (!list.is_array()) list = Json::array();
    list.push_back(answer);
}

void InputRecorder::load_units(std::uint64_t frame, int units) { entry(frame)["loadUnits"] = units; }

void InputRecorder::xr_tracking(std::uint64_t frame, const xr::Tracking& tracking) {
    Json& at = entry(frame);
    Json xr = xr_tracking_to_json(tracking, xrLast_);
    // A frame that changed twice keeps what its first change said of the hands the second left alone.
    if (auto old = at.find("xr"); old != at.end() && old->contains("hands"))
        for (const auto& [name, hand] : (*old)["hands"].items()) {
            Json& now = xr["hands"][name];
            if (now.is_null())
                now = hand;
            else if (now.contains("joints") && !now.contains("radii") && hand.contains("radii"))
                now["radii"] = hand["radii"];
        }
    at["xr"] = std::move(xr);
    xrLast_ = tracking;
}

void InputRecorder::xr_room(std::uint64_t frame, const real_room::RoomPtr& previous, const real_room::RoomPtr& next) {
    if (roomFrame_ != frame) {
        roomFrame_ = frame;
        roomBase_ = previous;
    }
    Json delta = real_room::delta_to_json(roomBase_, next);
    if (delta.empty())
        entry(frame).erase("room");
    else
        entry(frame)["room"] = std::move(delta);
}

void InputRecorder::xr_anchors(std::uint64_t frame, const anchors::SetPtr& set) {
    entry(frame)["anchors"] = anchors::to_json(set);
}

void InputRecorder::release_all(std::uint64_t frame) {
    for (Key k : std::set<Key>(keys_)) key(frame, k, false);
    for (MouseButton b : std::set<MouseButton>(buttons_)) mouse_button(frame, b, false);
    for (std::uint64_t id : std::set<std::uint64_t>(fingers_)) touch_end(frame, id);
    for (const std::string& a : std::set<std::string>(actions_)) action(frame, a, false);
    for (int i = 0; i < kMaxGamepads; ++i) gamepad_connected(frame, i, false);
}

void InputRecorder::timing(std::uint64_t frameEnd, double dt, int steps, double fixedDt) {
    if (frameEnd <= start_) return;
    while (timing_.size() + 1 < frameEnd - start_) timing_.push_back(Json::array({fixedDt, 1}));
    if (timing_.size() + 1 == frameEnd - start_) timing_.push_back(Json::array({dt, steps}));
}

void InputRecorder::set_date(const std::string& iso, int utcOffsetMinutes, const std::string& time) {
    date_ = iso;
    time_ = time;
    utcOffsetMinutes_ = utcOffsetMinutes;
}

Json InputRecorder::input() const {
    Json j = Json::object({{"frames", frames_}, {"timing", timing_}});
    if (!date_.empty()) {
        j["date"] = date_;
        if (!time_.empty()) j["time"] = time_;
        j["utcOffsetMinutes"] = utcOffsetMinutes_;
    }
    return j;
}

void InputRecorder::observe_key(Key k, bool down) {
    if (active_) key(now(), k, down);
}
void InputRecorder::observe_mouse_move(Vec2 p) {
    if (active_) mouse_position(now(), p);
}
void InputRecorder::observe_mouse_button(MouseButton b, bool down) {
    if (active_) mouse_button(now(), b, down);
}
void InputRecorder::observe_touch_begin(std::uint64_t id, Vec2 p) {
    if (active_) touch_begin(now(), id, p);
}
void InputRecorder::observe_touch_move(std::uint64_t id, Vec2 p) {
    if (active_) touch_move(now(), id, p);
}
void InputRecorder::observe_touch_end(std::uint64_t id) {
    if (active_) touch_end(now(), id);
}
void InputRecorder::observe_gamepad_connected(int index, bool connected) {
    if (active_) gamepad_connected(now(), index, connected);
}
void InputRecorder::observe_xr(const xr::Tracking& tracking) {
    if (active_) xr_tracking(now(), tracking);
}
void InputRecorder::observe_xr_room(const real_room::RoomPtr& previous, const real_room::RoomPtr& next) {
    if (active_) xr_room(now(), previous, next);
}
void InputRecorder::observe_xr_anchors(const anchors::SetPtr& /*previous*/, const anchors::SetPtr& next) {
    if (active_) xr_anchors(now(), next);
}
void InputRecorder::observe_gamepad_button(int index, GamepadButton b, bool down) {
    if (active_) gamepad_button(now(), index, b, down);
}
void InputRecorder::observe_gamepad_axis(int index, GamepadAxis a, float value) {
    if (active_) gamepad_axis(now(), index, a, value);
}
void InputRecorder::observe_action(const std::string& name, bool down) {
    if (active_) action(now(), name, down);
}
void InputRecorder::observe_back() {
    if (active_) back(now());
}
void InputRecorder::observe_release_all() {
    if (active_) release_all(now());
}
void InputRecorder::clipboard_read(const std::string& text) {
    if (active_) clipboard(now(), text);
}

}  // namespace fa
