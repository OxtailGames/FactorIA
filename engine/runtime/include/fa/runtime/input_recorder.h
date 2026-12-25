// Records the input a game receives, in the input replay format (`factoria run --headless --input`, game.input):
//   {"frames": {"<n>": {"keys": {"Space": true}, "mouse": {"position": [x, y], "left": true},
//                       "gamepad": [{"index": 0, "buttons": {"A": true}, "axes": {"LeftX": 0.5}}],
//                       "touch": [{"id": 1, "position": [x, y], "down": true}], "actions": {"move_left": true}, "back": true,
//                       "clipboard": "text",
//                       "http": [{"result": {"status": 200, "headers": {}, "text": "..."}}], "loadUnits": 3,
//                       "xr": {"state": "focused", "floor": true, "head": {"position": [x, y, z],
//                              "orientation": [x, y, z, w]}, "room": [width, depth], "recentred": 1}}},
//    "timing": [[dt, steps], ...], "date": "2026-10-23"}
// Frame numbers are relative to the start of the recording; an entry is applied BEFORE that frame runs, which is what the
// events received between two frames mean. Each frame's dt and fixed-step count go to "timing", so the replay runs the same
// frames (exact even when the window ran slower or faster than the fixed rate). An entry holds the LAST value of a key,
// button or action in that frame: a press and release between two frames record only the release (no edge in the replay).
// "xr" is what the game knows of a headset (fa/platform/xr_types.h) whenever it changes. Its "hands" {left, right}
// names only the hands that changed: {source, buttons, trigger, grip, stick, pad, gripPose, aimPose, joints, radii},
// the joints packed (xr::encode_joints) and the radii only when they change. Where the eyes look is never written.
//
// The Engine owns one (Engine::start_input_recording / stop_input_recording, the `input.record` command) and installs it as
// the Input observer: every key, mouse, touch, gamepad and Back event the game receives, from a window, a test, a script
// (game.input) or a replay, lands here. Nothing is recorded while it is stopped. No ImGui, no Engine: tests feed it directly.
// Not recorded (the replay format has no field for them): mouse wheel, locked-mouse movement, typed text. Clipboard reads and
// http.fetch answers are.
#pragma once

#include <array>
#include <bitset>
#include <cstdint>
#include <set>
#include <string>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/platform/input.h"

namespace fa {

// The "xr" field of a replay entry, of which "hands" holds those that differ from `before` (by default: any there is)
// and the gaze is never written. Reading it takes any file: false with `error` for anything that is not one; `out`
// holds what the game knew before the entry, whose hands stay where the entry says nothing of them.
Json xr_tracking_to_json(const xr::Tracking& tracking, const xr::Tracking& before = {});
bool xr_tracking_from_json(const Json& json, xr::Tracking& out, std::string& error);
// Whether the "frames" object of a replay has any "xr" entry (Engine::set_replay_headset).
bool replay_has_xr(const Json& frames);
// Some frame holds what the headset found of the player's real room (its shape, or the game's anchors and what it calls
// the saved ones): such a recording stays on the machine that made it.
bool replay_has_real_world(const Json& frames);

class InputRecorder final : public InputObserver {
public:
    // Frames of the observer events and of clipboard_read() come from `*counter` (the engine's frame index).
    void set_frame_source(const std::uint64_t* counter) { source_ = counter; }
    // Starts (or restarts) recording at `startFrame`: everything recorded before is dropped.
    void start(std::uint64_t startFrame);
    // Stops listening; input() keeps what was recorded until the next start().
    void stop() { active_ = false; }
    bool recording() const { return active_; }
    std::uint64_t start_frame() const { return start_; }
    // Frames recorded so far (the length of "timing").
    std::size_t frame_count() const { return timing_.size(); }

    // -------- explicit-frame API (what the observer callbacks call)
    void key(std::uint64_t frame, Key k, bool down);
    void mouse_position(std::uint64_t frame, Vec2 p);
    void mouse_button(std::uint64_t frame, MouseButton b, bool down);
    // One gamepad event, in order with the others of its frame. Repeats of a state the pad already has are dropped (a
    // platform poll feeds the same axis values every frame).
    void gamepad_connected(std::uint64_t frame, int index, bool connected);
    void gamepad_button(std::uint64_t frame, int index, GamepadButton b, bool down);
    void gamepad_axis(std::uint64_t frame, int index, GamepadAxis a, float value);
    void touch_begin(std::uint64_t frame, std::uint64_t id, Vec2 p);
    void touch_move(std::uint64_t frame, std::uint64_t id, Vec2 p);
    void touch_end(std::uint64_t frame, std::uint64_t id);
    void back(std::uint64_t frame);
    // An action forced down or released ("actions" of the replay entry, played back with set_action_override).
    void action(std::uint64_t frame, const std::string& name, bool down);
    // What a clipboard read returned during `frame` ("clipboard" of the replay entry): the replay puts that text on the
    // clipboard before the frame, so a paste plays back the same. The first read of a frame wins (a later one may be a
    // text the game wrote).
    void clipboard(std::uint64_t frame, const std::string& text);
    // What an http.fetch made during `frame` got ("http" of the replay entry, in request order): {"result": {status, headers,
    // text}} or {"error": code, "message", "hint"}. The replay queues them in the fake HTTP client, so the game's requests get
    // the same answers without a network. The Engine feeds them from PlatformServices' http log (frame = that of the request).
    void http(std::uint64_t frame, const Json& answer);
    // How many background-load units `frame` took ("loadUnits" of the replay entry; docs/PERFORMANCE.md, "Background
    // loading"): a game with a window takes what is ready, so the replay takes the same count and gets the same frames.
    // The Engine records it on every frame a background load runs, 0 included.
    void load_units(std::uint64_t frame, int units);
    // What the game knows of a headset from `frame` on ("xr" of the replay entry).
    void xr_tracking(std::uint64_t frame, const xr::Tracking& tracking);
    // The frame's "room" entry: what changes the player's room from what it was before the frame (real_room::delta_to_json).
    void xr_room(std::uint64_t frame, const real_room::RoomPtr& previous, const real_room::RoomPtr& next);
    // The frame's "anchors" entry: every anchor as the headset has it from this frame on (anchors::to_json).
    void xr_anchors(std::uint64_t frame, const anchors::SetPtr& set);
    // Everything held is let go (focus lost, Pause, Input::release_all): keys, mouse buttons, fingers, pads.
    void release_all(std::uint64_t frame);
    // After the engine ran up to frame `frameEnd` (exclusive): the last frame took `dt` and ran `steps` fixed steps.
    // Frames before it that were not reported were engine.step(1) calls (Step button, game.step): [fixedDt, 1].
    void timing(std::uint64_t frameEnd, double dt, int steps, double fixedDt);
    // The calendar date the recording plays on (game.today()): "date", "time" and "utcOffsetMinutes" of the replay, so the
    // replay sees the same day (a daily seed, a calendar event). Not set = the file has neither.
    void set_date(const std::string& iso, int utcOffsetMinutes, const std::string& time = "");
    // The replay recorded so far.
    Json input() const;

    // -------- InputObserver (active only while recording)
    void observe_key(Key k, bool down) override;
    void observe_mouse_move(Vec2 p) override;
    void observe_mouse_button(MouseButton b, bool down) override;
    void observe_touch_begin(std::uint64_t id, Vec2 p) override;
    void observe_touch_move(std::uint64_t id, Vec2 p) override;
    void observe_touch_end(std::uint64_t id) override;
    void observe_gamepad_connected(int index, bool connected) override;
    void observe_xr(const xr::Tracking& tracking) override;
    void observe_xr_room(const real_room::RoomPtr& previous, const real_room::RoomPtr& next) override;
    void observe_xr_anchors(const anchors::SetPtr& previous, const anchors::SetPtr& next) override;
    void observe_gamepad_button(int index, GamepadButton b, bool down) override;
    void observe_gamepad_axis(int index, GamepadAxis a, float value) override;
    void observe_back() override;
    void observe_action(const std::string& name, bool down) override;
    void observe_release_all() override;
    // A clipboard read of the running game, in the current frame.
    void clipboard_read(const std::string& text);

private:
    real_room::RoomPtr roomBase_;  // the room before the frame of roomFrame_
    std::uint64_t roomFrame_ = ~std::uint64_t{0};
    xr::Tracking xrLast_;  // the last one recorded
    struct Pad {
        bool connected = false;
        std::bitset<std::size_t(GamepadButton::Count)> buttons;
        std::array<float, std::size_t(GamepadAxis::Count)> axes{};
    };
    Json& entry(std::uint64_t frame);
    std::uint64_t now() const { return source_ ? *source_ : start_; }
    static const char* button_name(MouseButton b);
    void pad_event(std::uint64_t frame, int index, const char* group, const char* name, Json value);

    const std::uint64_t* source_ = nullptr;
    bool active_ = false;
    std::string date_, time_;
    int utcOffsetMinutes_ = 0;
    std::uint64_t start_ = 0;
    Json frames_ = Json::object();
    Json timing_ = Json::array();
    std::set<Key> keys_;
    std::set<MouseButton> buttons_;
    std::set<std::uint64_t> fingers_;
    std::set<std::string> actions_;
    std::array<Pad, kMaxGamepads> pads_;
};

}  // namespace fa
