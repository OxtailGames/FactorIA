// A player's headset and hands in a replicate session (docs/XR.md, "Multiplayer"). The machine of the player that owns a
// rig (XROrigin with Networked) moves it: it says where the origin is and where the head and hands are in it (Msg::Rig),
// the server checks that, writes it in its copy and tells the others (Msg::RigPose). The server's own placement of a rig
// goes to the owner as Msg::RigPlace and wins over the poses sent before it.
#pragma once

#include <cstdint>
#include <deque>
#include <map>
#include <set>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "net_internal.h"
#include "xr_play.h"

namespace fa::net {

// A rotation in 35 bits and the parts of a rig in 10 bytes and a few bits each; fuzzed with the messages. A part is
// said to the millimetre, up to 32.767 m from its origin on each axis.
void write_rig_rotation(BitWriter& out, Quat rotation);
Quat read_rig_rotation(BitReader& in);
void write_rig_parts(BitWriter& out, const XrRigPose& parts);
void read_rig_parts(BitReader& in, XrRigPose& parts);

class NetRig {
public:
    explicit NetRig(Replication::State& s) : s_(s) {}

    // The server.
    bool on_rig(Peer& peer, BitReader& in);  // a Msg::Rig, past its type byte; false: it cannot be read
    void before_step();                      // what the owners said goes into the world
    void send();                             // at the send rate: the corrections, and where every rig's parts are
    void drop_peer(std::uint32_t peer);      // nothing of its is heard any more: the server's copy stays where it is

    // A client.
    bool on_pose(BitReader& in);   // a Msg::RigPose, past its type byte
    bool on_place(BitReader& in);  // a Msg::RigPlace, past its type byte
    void apply(double at);         // the parts of the others' rigs, as of that tick of the server's
    void after_step();             // tells the server where this player's rig is
    bool mine(Entity e) const;     // where `e` is, is this machine's to say

    void reset();  // another scene or another role

private:
    struct ServerRig {
        Entity e = kNullEntity;
        std::uint32_t peer = 0;
        std::uint64_t epoch = 0;  // of the server's placement the owner has to have seen
        std::uint64_t seq = 0;    // of the newest message heard
        std::uint64_t heard = 0;  // the tick of the newest pose taken
        double budget = 0;        // metres it may still move at once
        std::uint32_t space = 0;  // the net id of what `at` and `rotation` are from (its nearest such parent); 0: world
        DVec3 at;                 // where the server has the origin, in that
        Quat rotation;
        Transform written;  // the origin's, as this class left it: another one is the server's placement
        DVec3 origin;       // the world's floating origin when it did
        XrRigPose parts;
        bool fresh = false;  // `at`, `rotation` and `parts` are to be written
        bool placeDue = false;
        bool off = false;        // the owner's headset is off
        bool news = false;       // `parts` the others have not been told
        std::uint64_t told = 0;  // the tick they last were
    };
    struct Sample {
        double tick = 0;
        XrRigPose parts;
    };

    bool rig_of(Entity e, std::uint32_t owner) const;
    void rebase(ServerRig& rig);       // `at` and `written` are what the world has now
    void place_again(ServerRig& rig);  // what was sent before is not where it is, and the owner is told where
    void refill(ServerRig& rig);       // all of `budget` again: a new record, or the game has placed it
    double cap() const;
    void tell(std::uint32_t netId, std::uint32_t owner, const XrRigPose& parts);
    Entity origin_of(std::uint32_t netId) const;  // a client's
    bool replaying() const;

    Replication::State& s_;
    // The server.
    std::map<std::uint32_t, ServerRig> rigs_;  // by net id
    std::uint64_t epochs_ = 0;
    std::set<std::uint32_t> warned_;   // peers told once that a pose of theirs was refused
    std::set<std::uint32_t> flooded_;  // and once that they say too much
    bool hostShown_ = false;           // the server's own player has been told about
    std::uint64_t hostDue_ = 0;        // the tick it is told about again
    // A client.
    std::uint32_t netId_ = 0;  // the rig this machine says; 0: none
    std::uint64_t epoch_ = 0;  // 0: the server has not said where it is yet
    bool lost_ = false;        // the server's place is under another parent than here: asked for until it is not
    bool told_ = false;        // the server has been told of the rig with its headset on
    std::uint64_t seq_ = 0;
    int wait_ = 0;                                        // steps until the next message
    std::map<std::uint32_t, std::deque<Sample>> others_;  // by net id
};

}  // namespace fa::net
