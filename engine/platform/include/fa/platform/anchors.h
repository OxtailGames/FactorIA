// Anchors: places of the real world that the headset keeps track of (docs/XR_MIXED_REALITY.md, "Anchors"). The game
// names them. What the headset (real or simulated) says of them is game input like the room: the simulation reads one
// immutable Set from Input, so a recording replays it. What the game asks for goes the other way, as Requests.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <set>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa::anchors {

inline constexpr std::size_t kMaxAnchors = 64;
inline constexpr std::size_t kMaxName = 64;
inline constexpr std::size_t kMaxId = 256;  // of what the device calls a saved anchor

// Pending: asked for, no answer yet. Tracked: its pose is good. Lost: it was tracked and the headset does not see where
// it is now (the pose is the last one). NotFound: loaded, and the device no longer has it or cannot place it here.
// Failed: the request could not be carried out (`error` says why).
enum class State : std::uint8_t { Pending, Tracked, Lost, NotFound, Failed };
std::string_view to_string(State state);

struct Anchor {
    std::string name;
    State state = State::Pending;
    Vec3 position{};  // in the tracking origin's space
    Quat orientation{};
    std::string saved;  // what the device calls it once it keeps it for later sessions; empty: not saved
    std::string error;  // why the last request of this anchor did not work; empty: it did
    bool operator==(const Anchor& o) const {
        return name == o.name && state == o.state && position == o.position && orientation.x == o.orientation.x &&
               orientation.y == o.orientation.y && orientation.z == o.orientation.z &&
               orientation.w == o.orientation.w && saved == o.saved && error == o.error;
    }
};

struct Set {
    std::vector<Anchor> anchors;  // ordered by name
    const Anchor* find(std::string_view name) const;
};
using SetPtr = std::shared_ptr<const Set>;

struct Request {
    enum class Kind : std::uint8_t { Create, Load, Save, Remove };
    Kind kind = Kind::Create;
    std::string name;
    Vec3 position{};  // Create: in the tracking origin's space
    Quat orientation{};
    std::string id;  // Load, Save, Remove: what the save data says the device calls it ("" when it was never saved)
};

struct Change {
    enum class Kind : std::uint8_t { Found, Lost, Saved, NotFound, Failed, Removed };
    Kind kind = Kind::Found;
    std::string name;
    std::string saved;
    std::string error;
};

// What happened between two sets, by anchor name. `next` null is a session that ended: what was tracked is lost, and
// nothing is removed.
std::vector<Change> changes(const SetPtr& previous, const SetPtr& next);

// [{name, state, position: [x,y,z], rotation: [x,y,z,w], saved?, error?}]; from_json refuses more than kMaxAnchors,
// long or repeated names and numbers that are not finite, naming `pointer`.
Json to_json(const SetPtr& set);
Result<SetPtr> from_json(const Json& list, const std::string& pointer);

// The anchors a source holds, published as an immutable Set: the same pointer while nothing changes.
class Book {
public:
    // Adds or replaces the anchor of this name. False when there are kMaxAnchors others already.
    bool put(Anchor anchor);
    void erase(std::string_view name);
    void clear();
    const Anchor* find(std::string_view name) const;
    SetPtr set() const;  // null while there is nothing

private:
    std::vector<Anchor> anchors_;
    mutable SetPtr published_;
    mutable bool dirty_ = false;
};

// The anchors of xr.simulate's headset. What it saves it names after where it is, so a later run finds it at the same
// place of the same simulated room; `missing` names are what it cannot place (a room the player is not in).
class Simulated {
public:
    void apply(const Request& request);
    // The headset corrects itself: the anchor is where this says from now on. False when there is no such anchor.
    bool move(std::string_view name, Vec3 position, Quat orientation);
    bool set_tracked(std::string_view name, bool tracked);
    void set_missing(std::set<std::string> names);
    SetPtr set() const { return book_.set(); }

private:
    Book book_;
    std::set<std::string> missing_;
};

}  // namespace fa::anchors
