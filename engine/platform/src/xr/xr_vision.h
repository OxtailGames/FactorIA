// What visionOS's ARKit and spatial events say of the player and the room, in the engine's terms (M124): the hands, the
// system's pinch, spatial controllers, planes and scanned meshes, the light and the anchors. Nothing here is visionOS's
// own (compositor_host_visionos.mm only turns ARKit's objects into these plain values), so every platform compiles it
// and the tests run it with made-up values.
//
// Space: "origin" is ARKit's world origin (on the floor, under where the app started), right-handed, +Y up, -Z forward,
// in metres: the engine's tracking space but for `centre`, which OriginSpace::Local subtracts.
#pragma once

#include <array>
#include <cstdint>
#include <deque>
#include <map>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/platform/anchors.h"
#include "fa/platform/real_sense.h"
#include "fa/platform/room.h"
#include "fa/platform/xr_types.h"

namespace fa::xr::vision {

// The rotation of a rigid transform as a quaternion.
Quat rotation_of(const Mat4& transform);
// A rotation whose -Z is `forward` and whose +Y is as near to `up` as it can be; identity when `forward` has no length.
Quat look(Vec3 forward, Vec3 up = {0, 1, 0});

// --- Hands -----------------------------------------------------------------------------------------------------------

// ARKit's hand skeleton, numbered as ar_hand_skeleton_joint_name_t: the wrist; the thumb's knuckle, intermediate base,
// intermediate tip and tip; then index, middle, ring and little with a metacarpal, a knuckle, an intermediate base, an
// intermediate tip and a tip each; then two joints of the forearm, which the engine has no use for.
inline constexpr int kArkitJoints = 27;
inline constexpr int kArkitWrist = 0, kArkitThumbKnuckle = 1, kArkitIndexMetacarpal = 5, kArkitForearmWrist = 25;

struct RawHand {
    bool present = false;  // ARKit has an anchor of this hand and tracks it
    Mat4 originFromAnchor = Mat4::identity();
    std::array<Vec3, kArkitJoints> joints{};  // in the anchor's space
};

// The 26 joints every headset fills (OpenXR's order and axes: -Z along the bone towards the tip, +Y out of the back of
// the hand), relative to `centre`. ARKit has no palm joint (it is the middle of the middle finger's first bone) and no
// radii (those of an adult hand). Inactive when the hand is not present or its numbers are not finite.
HandJoints hand_joints(const RawHand& raw, Hand side, Vec3 centre);

// --- The system's pinch ----------------------------------------------------------------------------------------------

// One event of SwiftUI's SpatialEventCollection, as the app's shell hands it over.
struct PinchEvent {
    enum class Phase : u8 { Active, Ended, Cancelled };
    std::uint64_t id = 0;  // the event's identity while it lasts
    Phase phase = Phase::Active;
    int chirality = 0;    // 1 left, 2 right; 0 the system does not say
    bool hasRay = false;  // selectionRay (in origin space): where the eyes looked
    Vec3 rayOrigin{}, rayDirection{0, 0, -1};
    bool hasPose = false;  // inputDevicePose: where the pinching fingers are
    Vec3 position{};
    Quat orientation{};
};

// Events from the thread that receives them (the app's main thread) to the game's.
class PinchQueue {
public:
    void push(const PinchEvent& event);
    std::vector<PinchEvent> take();

private:
    std::mutex mutex_;
    std::vector<PinchEvent> events_;
    bool overflowed_ = false;  // events were lost: every pinch is cancelled
};
PinchQueue& pinch_queue();  // the process's: the shell pushes, the host takes

// A spatial controller tracked by ARKit (visionOS 26), with what its buttons say.
struct RawController {
    bool present = false;
    Mat4 originFromGrip = Mat4::identity(), originFromAim = Mat4::identity();
    Vec3 velocity{}, angularVelocity{};  // m/s, rad/s, in origin space
    bool velocityValid = false;
    ControllerState controls;
};

// The two hands of the engine, frame by frame, from ARKit's hands, the system's pinches and spatial controllers.
//
// The system's pinch is the only press: the joints give poses and how near a pinch is, and never press by themselves,
// so one pinch is not delivered twice (the event needs no permission, is there for every pinch and knows when the
// system cancels it). While pinched, `aim` is the ray the eyes gave when it began, moved as far as the hand has moved
// since; a hand takes one pinch at a time and there are at most two.
class Hands {
public:
    void reset();
    void let_go();  // the next frame shows the pinches that were held as cancelled
    void push(const std::vector<PinchEvent>& events);
    // `head` and everything returned is relative to `centre`; the raw values are not.
    std::array<HandState, 2> frame(const std::array<RawHand, 2>& raw, const std::array<RawController, 2>& controllers,
                                   const Pose& head, Vec3 centre);

private:
    struct Slot {
        bool active = false, ending = false;
        std::uint64_t id = 0;
        bool hasRay = false, hasPose = false;
        Vec3 rayOrigin{}, rayDirection{0, 0, -1};
        Vec3 start{}, position{};  // of the pinching fingers
        Quat orientation{};
        Vec3 gripOffset{};  // from the pinching fingers to the palm's grip, while joints were seen
    };
    void apply_events(const std::array<RawController, 2>& controllers, const Pose& head, Vec3 centre);
    void update(Slot& slot, const PinchEvent& event);
    void forget(std::uint64_t id);

    std::array<Slot, 2> slots_;
    std::deque<PinchEvent> pending_;
    std::deque<std::uint64_t> cut_;  // pinches let go here that the system has not ended: the rest of them is not read
};

// --- The room --------------------------------------------------------------------------------------------------------

struct RawPlane {
    std::string id;  // unique among the pieces
    real_room::Label label = real_room::Label::Unknown;
    Mat4 originFromAnchor = Mat4::identity();
    Mat4 anchorFromExtent = Mat4::identity();  // the rectangle's frame: width along its x, height along its y
    float width = 0, height = 0;
    std::vector<Vec3> vertices;  // the plane's outline as triangles, in the anchor's space
    std::vector<u32> indices;
};
// The plane as a piece of the room: +Y its normal, the outline of its triangles (its rectangle when there are none or
// too many) as the polygon.
real_room::Piece plane_piece(const RawPlane& plane);

struct RawMesh {
    std::string id;
    Mat4 originFromAnchor = Mat4::identity();
    std::vector<Vec3> vertices;  // in the anchor's space
    std::vector<u32> indices;    // three per triangle
};
real_room::Piece mesh_piece(RawMesh mesh);

// The pieces ARKit has told of, kept on its queue and read by the game. Past `kMaxStored` new ones are left out.
class RoomStore {
public:
    static constexpr std::size_t kMaxStored = 1024;
    void put(real_room::Piece piece);
    void remove(const std::string& id);
    void looked();  // a provider answered: an empty room is now known to be empty, not unknown
    void clear();
    // Publishes what has changed since the last call, on the caller's (ARKit's) thread.
    void publish();
    // The last published room, moved so that `centre` is the origin. Null: nothing is known yet.
    real_room::RoomPtr room(Vec3 centre) const;

private:
    mutable std::mutex mutex_;
    std::map<std::string, real_room::Piece> pieces_;
    bool dirty_ = false, seen_ = false;
    real_room::RoomPtr published_;
    mutable real_room::RoomPtr source_, moved_;
    mutable Vec3 movedBy_{};
};

// --- The light -------------------------------------------------------------------------------------------------------

inline constexpr int kMaxCubeSide = 64;
// The light of an environment cube as ARKit's light estimation gives it: six faces (+X, -X, +Y, -Y, +Z, -Z, as Metal
// numbers them) of `side` x `side` linear Display P3 RGBA values, turned by `orientation` into origin space. Invalid
// when the sizes do not match or the side is past kMaxCubeSide.
real_light::Estimate light_from_cube(int side, const std::vector<float>& rgba, const Quat& orientation);

// --- Anchors ---------------------------------------------------------------------------------------------------------

// What ARKit's world tracking says of its world anchors. An id is the anchor's UUID.
struct AnchorEvent {
    enum class Kind : u8 {
        Updated,  // added or moved: id, originFromAnchor, tracked
        Gone,     // ARKit removed it
        Added,    // the answer to add(serial): ok, id, originFromAnchor, error
        Removed,  // the answer to remove(serial): ok, error
        Listed    // the answer to list(serial): ok, ids, error
    };
    Kind kind = Kind::Updated;
    std::uint32_t serial = 0;
    bool ok = false, tracked = false;
    std::string id, error;
    Mat4 originFromAnchor = Mat4::identity();
    std::vector<std::string> ids;
};

// The calls of ARKit's that keep anchors; each answers later with an event of the same serial.
class AnchorPlatform {
public:
    virtual ~AnchorPlatform() = default;
    virtual void add(std::uint32_t serial, const Mat4& originFromAnchor) = 0;
    virtual void list(std::uint32_t serial) = 0;
    virtual void remove(std::uint32_t serial, const std::string& id) = 0;
};

// The engine's anchors over ARKit's. visionOS keeps every world anchor for the app by itself, so saving one only says
// what to call it, and the ones never saved are removed when the session ends. Every request is answered.
class Anchors {
public:
    void apply(const anchors::Request& request, AnchorPlatform& platform, Vec3 centre);
    // The same request when it cannot be carried out (the player said no): it fails with `error`.
    void deny(const anchors::Request& request, const std::string& error);
    void event(const AnchorEvent& event, AnchorPlatform& platform, Vec3 centre);
    // The session's clock (ns), once a frame: one loaded that the headset does not place in kLoadWait is not found, and
    // is found all the same if it is placed later (ARKit does not say that an anchor belongs to another room). A pause
    // between two frames counts as kLongestStep.
    void tick(i64 time);
    static constexpr i64 kLoadWait = 10'000'000'000;
    static constexpr i64 kLongestStep = 250'000'000;
    // Removes what was never saved and forgets everything.
    void end(AnchorPlatform& platform);
    anchors::SetPtr set() const { return book_.set(); }

private:
    struct Held {
        std::string id;  // "" while ARKit has not said
        bool saved = false, loading = false;
        i64 waited = 0;  // of `loading`, while the game runs (tick()); -1: said not found
    };
    struct Flight {
        std::uint32_t serial = 0;
        std::string name, id;
        bool listing = false;
    };
    void drop(const std::string& name, AnchorPlatform& platform, bool removeKept);
    void place(const std::string& name, const Mat4& transform, bool tracked, Vec3 centre);

    anchors::Book book_;  // numbers from 1, apart from those of XrPlay's refusals
    std::map<std::string, Held> held_;
    std::vector<Flight> flights_;
    std::map<std::string, AnchorEvent> seen_;  // the latest of each anchor ARKit told of
    std::uint32_t serial_ = 0;
    i64 tickedAt_ = 0;
};

}  // namespace fa::xr::vision
