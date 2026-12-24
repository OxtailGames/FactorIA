// Judging hits in the past (docs/design/NETWORK_PREDICTION.md, "Judging hits"): the server keeps where the colliders of
// the entities with Networked.rewindHits were, and a player's queries see them as that player's machine drew them.
// Private to fa_runtime.
#pragma once

#include <cstdint>
#include <vector>

#include "fa/physics/physics.h"

namespace fa::net {

class HitHistory {
public:
    static constexpr double kSeconds = 0.4;  // how far back a hit can be judged

    void record(World& world, std::uint64_t tick, int tickRate);  // after a server step
    // Into `out`: the colliders of the entities `peer` does not own, as they were at `view` (server ticks, between two
    // recorded ones in proportion; outside what is kept, the nearest).
    void at(double view, std::int32_t peer, std::vector<PastPose>& out) const;
    void clear();
    std::size_t kept() const;  // colliders in the latest recorded tick

private:
    struct Sample {
        PastPose pose;
        std::int32_t owner = 0;
    };
    struct Frame {
        std::uint64_t tick = 0;       // 0: empty
        std::vector<Sample> samples;  // by entity
    };
    std::vector<Frame> ring_;
    std::vector<Entity> stack_;
    std::size_t latest_ = 0;
};

}  // namespace fa::net
