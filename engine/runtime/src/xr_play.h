// The headset of one running game (docs/design/XR.md, "The session in the game's loop"): a real xr::Session, or the simulated
// headset of xr.simulate, which stands where the session would. The engine makes one only when asked (factoria.json
// "xr", xr.start, xr.simulate), so a flat game has none of this. Once per frame it takes the head's pose and the state
// and gives them to fa::Input, where the recorder, a snapshot and a replay find them: the simulation reads them there
// and never here.
#pragma once

#include <array>
#include <chrono>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/platform/input.h"
#include "fa/platform/room.h"
#include "fa/platform/xr.h"
#include "fa/platform/xr_hands.h"
#include "fa/scene/xr_origin.h"
#include "xr_timing.h"

#include "xr_real_sense.h"

namespace fa {

class Input;
class World;
struct XROrigin;

class XrPlay {
public:
    XrPlay();
    ~XrPlay();  // ends the session and gives the window its vsync back
    XrPlay(const XrPlay&) = delete;
    XrPlay& operator=(const XrPlay&) = delete;

    // A real session. `ownsWindow`: the game has a window whose vsync must not pace it while the headset does.
    Result<void> start(const xr::SessionOptions& options, bool ownsWindow);
    // The simulated headset: starts it, or changes what `options` names (xr.simulate). `step`: the fixed step of the
    // call, which the keys of a path count from. `localSpace`: the scene asked for the origin at the head's height.
    // CommandError on a bad option, and then nothing changes.
    void simulate(const Json& options, u64 step, bool localSpace);
    bool simulated() const;
    // Seeing the real world (docs/XR_MIXED_REALITY.md). Whether the headset can show it, what stands for it in the
    // simulated one (xr.simulate "realWorld"), and whether the frame being drawn does.
    bool can_see_through() const;
    std::string simulated_real_world() const;
    void set_see_through(bool on);
    // Whether the game uses the player's room now (an enabled RealRoom, game.xr.room()): a headset is asked only then.
    void set_room_wanted(bool on);
    // What the active XROrigin asks of the real world (xr_real_sense.h): its depth, with the player's hands in it or
    // not, and its light. frame().depth holds the first; real_light() what the second has become.
    void set_real_wanted(bool depth, bool hands, bool light);
    const RealLightShown& real_light() const { return realLight_; }
    void stop();  // the next frames end the session; done() then
    // factoria.json "xr": {"handsAsControllers"}: a tracked hand's pinch and fist are the trigger and the grip.
    void set_hands_as_controllers(bool on) { handsAsControllers_ = on; }
    // factoria.json "xr": {"eyeGaze"}: the simulated headset has a gaze only then, as a real one.
    void set_eye_gaze(bool on) { eyeGaze_ = on; }
    void set_render_scale(double scale) { renderScale_ = scale; }  // factoria.json xr.renderScale
    void recenter();  // at the next frame: where the head is now, and the way it looks, become the centre

    // One frame of the game, before its fixed steps: `step` is the count of steps once they ran, `dt` the frame's time.
    // Begins the headset's frame (a real session waits here for it) and feeds `input`.
    void frame_begin(Input& input, u64 step, double dt);
    void frame_end(const std::vector<HapticRequest>& haptics);  // hands the headset's frame back
    // A frame of a paused engine: the session is kept alive and nothing is fed to the game. Its headset frame stays open
    // for what is drawn: frame_end() hands it back.
    void idle(const std::vector<HapticRequest>& haptics);
    // What the game asked of its anchors, in the space the game sees (recentred). The answer comes with a later frame.
    void anchor_requests(const std::vector<anchors::Request>& requests);
    bool paced() const { return paced_; }  // the headset's frames pace the loop
    bool done() const { return done_; }
    bool stopping() const { return stopping_; }  // asked to end, or lost: the next frames end it
    // A browser's session that waits for the player to click the page's button: nothing has started yet.
    bool waiting() const { return !stopping_ && session_ && session_->pending(); }
    bool asking() const { return waiting() && session_->asking(); }  // clicked: the browser asks the player now
    void relabel(const std::string& buttonText);                     // of that button, when the game's language changes
    bool closed_by_runtime() const { return closedByRuntime_; }
    // Where this frame's two eyes are drawn in a browser's headset; null for every other session.
    const xr::PageLayer* page_layer() const {
        return openFrame_ && data_.layer.framebuffer != 0 ? &data_.layer : nullptr;
    }

    // Just before the frame is drawn: an operating system's compositor gives the newest poses (Session::latch).
    void latch();
    // The session shows the eyes the engine hands it instead of swapchains or a window (Session::takes_eye_images).
    bool takes_eye_images() const { return session_ && session_->takes_eye_images(); }
    bool blends_by_depth() const { return session_ && session_->blends_by_depth(); }  // Session::blends_by_depth
    void submit_eyes(const xr::EyeImages& images);
    bool eye_depth_sent() const { return eyeDepthSent_; }  // the last eyes handed over had their depth

    xr::SessionState state() const { return waiting() ? xr::SessionState::Off : tracking_.state; }
    const xr::FrameData& frame() const { return data_; }  // of this frame, for drawing
    // The head of this frame's headset frame, recentred, for drawing. Nothing for the simulated headset (the camera's
    // Transform is what is drawn), without a frame, or while the orientation is not valid.
    std::optional<xr::Tracking> frame_tracking() const;
    const xr::Tracking& tracking() const { return tracking_; }  // of this frame, what the next step reads
    // From the runtime's space, in which the views and layers are placed, to the space of the XROrigin entity: the
    // recentre and the height added without a floor.
    Mat4 tracking_to_origin(const XROrigin& origin) const;
    // The pixels of one eye's image: what the runtime recommends, or the simulated headset's size.
    std::array<int, 2> eye_size() const;
    Json describe() const;  // for xr.info
    // What the frames of this headset cost (fed by frame_end; the engine adds the GPU times).
    XrTiming& timing() { return timing_; }
    const XrTiming& timing() const { return timing_; }

private:
    void haptics(const std::vector<HapticRequest>& requests);
    // The room of this frame, recentred, into `input` (xr_room.cpp).
    void feed_room(Input& input, xr::SessionState state);
    real_room::RoomPtr source_room() const;  // what the headset, real or simulated, says of it
    xr::Access access(xr::Need need);        // NotAsked until the game uses it
    void pass_anchors();                     // what the game asked goes on once the player has answered
    void feed_anchors(Input& input, xr::SessionState state);
    anchors::SetPtr source_anchors() const;
    struct Simulated;
    xr::Tracking sample_simulated(const Input& input, u64 step, double dt);
    xr::Tracking sample_session();
    void poll_session();
    // Vsync is off only while the headset's frames pace the loop: a session with no frame would spin it unbounded.
    void pace(bool headsetFrame);
    void apply_recentre(xr::Tracking& tracking);
    void move_to_centre(xr::Pose& pose) const;  // of the last recentre
    void sample_real();                         // the simulated headset's depth and light of the frame just sampled
    void real_sense(double dt);                 // the hands left out of frame().depth, and real_light()

    std::unique_ptr<xr::Session> session_;
    std::unique_ptr<Simulated> simulated_;
    xr::Frame openFrame_;
    xr::FrameData data_{};
    xr::Tracking tracking_{.state = xr::SessionState::Waiting};
    Vec3 centre_{};  // of the last recentre: a place on the floor and a heading
    float heading_ = 0;
    u32 recentred_ = 0;
    int stopFrames_ = 0;
    bool stopping_ = false;
    bool recentreAsked_ = false;
    bool closedByRuntime_ = false;
    bool done_ = false;
    bool ownsWindow_ = false;  // the window's vsync is the session's to turn off
    bool handsAsControllers_ = true;
    bool eyeGaze_ = false;
    double renderScale_ = 1.0;
    bool seeingThrough_ = false;
    bool vibrating_ = false;                                          // a controller may still be vibrating
    std::array<std::array<xr::Pose, 2>, xr::kHandCount> previous_{};  // each hand's grip and aim of the frame before
    std::array<xr::HandGestures, xr::kHandCount> gestures_{};         // of each bare hand, between frames
    bool restoreVsync_ = false;
    bool paced_ = false;
    bool eyeDepthSent_ = false;
    XrTiming timing_;
    // Of the headset frame that is open: when its wait ended, and how long that wait was (a real session only).
    std::chrono::steady_clock::time_point begun_{};
    double waitMs_ = 0;
    real_room::RoomPtr roomSource_, roomShown_;  // source_room() as last seen, and recentred
    u32 roomRecentred_ = 0;
    anchors::SetPtr anchorSource_, anchorShown_;  // as last seen, and recentred
    u32 anchorRecentred_ = 0;
    // What a headset that keeps no anchors answers; its numbers are apart from those of the source's own book.
    anchors::Book refusedAnchors_{0x80000000u};
    std::vector<anchors::Request> heldAnchors_;
    bool wantedRoom_ = false, wantedAnchors_ = false;  // the game has used it in this session
    bool roomOn_ = false;                              // the game uses the room now
    bool depthWanted_ = false, handsInDepth_ = true, lightWanted_ = false;
    RealLightShown realLight_;
};

// What `xr.simulate {"room": value}` makes of the room `current` (xr_room.cpp): "none" or null, a preset, a file of the
// project, {"pieces"} or {"set", "remove"}. CommandError when it is wrong.
real_room::RoomPtr xr_simulated_room(const Json& value, const real_room::RoomPtr& current);

// Where the head is in the space of an XROrigin with these settings (metres, before the origin's own transform):
// the height of a standing game is added where the runtime has no floor or no position.
xr::Pose xr_origin_pose(const XROrigin& settings, const xr::Tracking& tracking);

// Writes the head's pose into the local Transform of the head camera of the active XROrigin: what scripts, sounds and
// the gameplay of a step read. Nothing when the scene has no origin or the pose has no orientation.
void xr_apply_head(World& world, const xr::Tracking& tracking);

// The same for every XRTracked entity below the active XROrigin, and hides or shows the ones that ask for it.
void xr_apply_tracked(World& world, const xr::Tracking& tracking);
// A player's rig as a session says it (net_rig.h): the head and everything below an origin that follows a hand or the
// gaze, each where it is in the origin's space. One place per thing that can be followed, so two machines need no
// names to agree: 0 the head, 1..12 a XRTracked (by `track` and `pose`), 13 and 14 a XRHand (by side).
inline constexpr int kXrRigRoles = 15;
struct XrRigPose {
    std::uint16_t present = 0;  // the rig has something of that role
    std::uint16_t known = 0;    // and its pose is known
    std::array<Vec3, kXrRigRoles> position{};
    std::array<Quat, kXrRigRoles> rotation{};
};
XrRigPose xr_read_rig(const World& world, Entity origin);
// Puts them there, showing and hiding what asks to be hidden while its pose is not known.
void xr_write_rig(World& world, Entity origin, const XrRigPose& pose);
// Whether `e` is one of the things those roles stand for.
bool xr_rig_part(const World& world, Entity origin, Entity e);

// Switches back on an entity that is off only because its pose was lost: it is about to lose its XRTracked or XRHand, or
// is no longer below the origin.
void xr_give_back(World& world, Entity entity);

// The pose `point` of `track` has in tracking space; false when it is not known.
bool xr_tracked_pose(const xr::Tracking& tracking, XrTrack track, XrPoint point, xr::Pose& out);

// Where the tracking origin of the scene is in the world, with the height a runtime without a floor lacks: what a pose
// of tracking space is multiplied by to be a world pose. Identity when the scene has no XROrigin.
Mat4 xr_world_from_tracking(const World& world, const xr::Tracking& tracking);

// Sets the drawn poses (World::set_drawn_pose) of the head camera and the XRTracked entities from this frame's poses,
// which the simulation reads only at its next step. Clears them when `frame` is null.
void xr_draw_late(World& world, const xr::Tracking& tracking, const xr::FrameData* frame);

}  // namespace fa
