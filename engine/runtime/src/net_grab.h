// Who has a thing in hand in a replicate session (docs/XR_INTERACTION.md, "Over the network"). The interaction kit asks
// through XrOwnership and the server decides. While a client holds a thing, or it still flies from its hand, the thing
// is that client's: it says where it is (Msg::Grab) and the server puts it there.
#pragma once

#include <cstdint>
#include <map>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/runtime/xr_interaction.h"
#include "net_internal.h"

namespace fa::net {

class NetGrab : public XrOwnership {
public:
    explicit NetGrab(Replication::State& s) : s_(s) {}

    Answer request(World& world, Entity thing) override;
    bool lost(World& world, Entity thing) override;

    // The server: a Msg::Grab of `peer`, past its type byte. False: it cannot be read.
    bool on_grab(Peer& peer, BitReader& in);
    // A client: a Msg::GrabRefused, past its type byte. False: it cannot be read.
    bool on_refused(BitReader& in);
    void before_step();  // the server: what clients hold goes where they last said
    void after_step();   // a step ended, not one played again: holds are asked for, moved and ended
    // The server: what `peer` holds is let go. `leaves`: the player is gone for good, so what it holds that no other
    // player had is left to release_ownership (its onOwnerLeft); else it goes back to who had it.
    void drop_peer(std::uint32_t peer, bool leaves);
    void reset();  // another scene or another role: nothing is held through the session
    // The server: what is out of its owner's keeping now, for whoever takes this server's place.
    std::vector<Loan> loans() const;
    // A client: the pose and velocities of this entity are this machine's for now.
    bool mine(std::uint32_t netId) const;

private:
    // Of the server.
    struct Grip {
        Entity e = kNullEntity;
        std::uint32_t peer = 0;
        std::int32_t before = 0;  // who had it, and has it again afterwards
        bool flying = false;      // a client let go and still says where it is
        std::uint64_t heard = 0;  // the tick of the ask or of the newest pose
        std::uint64_t thrown = 0;
        DVec3 from;  // where it was let go (absolute), while it flies
        std::uint64_t seq = 0;
        bool posed = false;
        DVec3 position;
        Quat rotation;
        Vec3 velocity, angular;
    };
    // Of a client.
    struct Claim {
        enum class Phase : std::uint8_t { Asked, Held, Flying };
        Entity e = kNullEntity;
        Phase phase = Phase::Asked;
        std::uint64_t since = 0;  // the tick of the ask, or of the throw
        int still = 0;            // steps at rest while flying
        std::uint64_t seq = 0;    // of the poses sent
    };
    struct Pose {
        DVec3 position;
        Quat rotation;
        Vec3 velocity, angular;
    };

    Answer server_request(World& world, Entity thing);
    Answer client_request(World& world, Entity thing);
    void server_ask(Peer& peer, std::uint32_t netId, Entity e);
    void server_after_step();
    void client_after_step();
    void refuse(Peer& peer, std::uint32_t netId);
    void give(Entity e, std::uint32_t peer);
    void end_grip(std::map<std::uint64_t, Grip>::iterator it, bool give_back);
    void apply_pose(Entity e, const Pose& pose);
    bool within_reach(std::uint32_t peer, const Vec3& point, Entity thing, bool from_surface) const;
    bool replaying() const;
    std::int32_t self() const;
    std::int32_t owner_of(std::uint32_t netId) const;  // a client: as the server last said
    bool refused(std::uint32_t netId) const;
    void send_grab(std::uint8_t kind, std::uint32_t netId, const Claim* claim);
    std::uint64_t seconds(double s) const;

    Replication::State& s_;
    std::uint64_t now_ = 0;  // a client: steps run, the ones played again not counted (State::tick counts those)
    std::map<std::uint64_t, Grip> grips_;             // by Entity::bits()
    std::map<std::uint32_t, Claim> claims_;           // by net id
    std::map<std::uint32_t, std::uint64_t> refused_;  // net id -> the tick until which it stays refused
};

}  // namespace fa::net
