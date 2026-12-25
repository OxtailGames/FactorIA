// Anchors: places of the real world that the headset keeps track of (docs/XR_MIXED_REALITY.md, "Anchors"). The game
// names them. What the headset (real or simulated) says of them is game input like the room: the simulation reads one
// immutable Set from Input, so a recording replays it. What the game asks for goes the other way, as Requests.
// Every request a source answers changes the Set, also one that changes nothing else (a second save, the same refusal
// again, a removal of what is not there): the answer's number on the anchor, or a Reply when there is no anchor to
// carry it. So each answer reaches the game once, and a recording holds it.
#pragma once

#include <array>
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
inline constexpr std::size_t kMaxId = 256;      // of what the device calls a saved anchor
inline constexpr std::size_t kMaxReplies = 64;  // the latest answers about names that hold no anchor

// Pending: asked for, no answer yet. Tracked: its pose is good. Lost: it was tracked and the headset does not see where
// it is now (the pose is the last one). NotFound: loaded, and the device no longer has it or cannot place it here.
// Failed: the request could not be carried out (`error` says why).
enum class State : std::uint8_t { Pending, Tracked, Lost, NotFound, Failed };
std::string_view to_string(State state);

// What a request about an anchor was answered with (a removal is a Reply).
enum class Answer : std::uint8_t { Found, Saved, NotFound, Failed };
inline constexpr std::size_t kAnswers = 4;

struct Anchor {
    std::string name;
    State state = State::Pending;
    Vec3 position{};  // in the tracking origin's space
    Quat orientation{};
    std::string saved;  // what the device calls it once it keeps it for later sessions; empty: not saved
    std::string error;  // why the last request of this anchor did not work; empty: it did
    // The number of the last answer of each kind (by Answer), 0: none. A later answer has a greater number.
    std::array<std::uint32_t, kAnswers> answers{};
    bool operator==(const Anchor& o) const {
        return name == o.name && state == o.state && position == o.position && orientation.x == o.orientation.x &&
               orientation.y == o.orientation.y && orientation.z == o.orientation.z &&
               orientation.w == o.orientation.w && saved == o.saved && error == o.error && answers == o.answers;
    }
};

// An answer about a name that holds no anchor: it was removed, or there was no room to make one.
struct Reply {
    std::uint32_t number = 0;
    bool removed = false;  // else it failed, and `error` says why
    std::string name;
    std::string error;
    bool operator==(const Reply&) const = default;
};

struct Set {
    std::vector<Anchor> anchors;  // ordered by name
    std::vector<Reply> replies;   // oldest first, at most kMaxReplies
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

// What happened between two sets: the answers `next` has that `previous` had not, and the anchors that lost or
// recovered tracking. `next` null is a session that ended: what was tracked is lost, and nothing is removed.
std::vector<Change> changes(const SetPtr& previous, const SetPtr& next);

// [{name, state, position: [x,y,z], rotation: [x,y,z,w], saved?, error?, answers?: {found?, saved?, notFound?,
// failed?}}], or {anchors: [...], replies: [{number, name, removed?, error?}]} when there are replies; from_json takes
// either, and refuses more than kMaxAnchors or kMaxReplies, long or repeated names and numbers that are not finite,
// naming `pointer`.
Json to_json(const SetPtr& set);
Result<SetPtr> from_json(const Json& list, const std::string& pointer);

// Why a request that needs a new anchor is refused when the Book is full.
std::string full_error();

// The anchors a source holds, published as an immutable Set: the same pointer while nothing changes.
class Book {
public:
    Book() = default;
    // Numbers its answers from `after` + 1: two books whose sets one reader sees must not share numbers.
    explicit Book(std::uint32_t after) : number_(after) {}
    // Adds or replaces the anchor of this name. False when there are kMaxAnchors others already.
    bool put(Anchor anchor);
    // Answers a request about the anchor of this name; nothing when there is none.
    void answer(std::string_view name, Answer what);
    // The anchor of this name fails with `error` (made as Failed if it was not there), and the request is answered. A
    // full Book answers with a Reply instead.
    void fail(const std::string& name, const std::string& error);
    void refuse(const std::string& name, const std::string& error);  // a Reply: it failed, and there is no anchor of it
    void remove(const std::string& name);                            // forgets it, there or not, and answers
    void erase(std::string_view name);                               // forgets it and says nothing: it is replaced
    void clear();
    void reset();  // a new session: holds nothing and set() is null again, and the numbers go on
    const Anchor* find(std::string_view name) const;
    SetPtr set() const;  // null while there is nothing

private:
    void reply(Reply reply);

    std::vector<Anchor> anchors_;
    std::vector<Reply> replies_;
    std::uint32_t number_ = 0;
    mutable SetPtr published_;
    mutable bool dirty_ = false;
};

// The anchors of xr.simulate's headset. What it saves it names after where it is, so a later run finds it at the same
// place of the same simulated room; `missing` names are what it cannot place (a room the player is not in).
class Simulated {
public:
    void apply(const Request& request);
    // The same request on a headset that may not do it (the player said no): it fails with `error`, a removal still
    // forgets. Answered in the same set as the rest, so that no earlier answer reaches the game again when the player
    // changes their mind.
    void deny(const Request& request, const std::string& error);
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
