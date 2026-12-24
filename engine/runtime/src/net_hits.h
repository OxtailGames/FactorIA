// Judging hits in the past (docs/design/NETWORK_PREDICTION.md, "Judging hits"): the server keeps where the colliders of
// the entities with Networked.rewindHits were, and a player's queries see them as that player's machine drew them.
// Private to fa_runtime.
#pragma once

#include <algorithm>
#include <cstdint>
#include <vector>

#include "fa/physics/physics.h"

namespace fa::net {

// The smallest round trip of the last few seconds, in ticks. Held acknowledgements raise a smoothed average at once;
// they raise this only when every one of seconds is held.
class RttFloor {
public:
    void add(double sample, std::uint64_t tick, std::uint64_t span) {
        const std::uint64_t slice = tick / std::max<std::uint64_t>(span, 1) + 1;
        if (slice != slice_) {
            previous_ = slice == slice_ + 1 ? current_ : -1.0;
            current_ = sample;
            slice_ = slice;
        }
        current_ = std::min(current_, sample);
    }
    double value(double otherwise) const {
        if (current_ < 0.0) return otherwise;
        return previous_ < 0.0 ? current_ : std::min(previous_, current_);
    }

private:
    double previous_ = -1.0, current_ = -1.0;
    std::uint64_t slice_ = 0;
};

// How many ticks before now a player's query may be judged: the shortest round trip measured, a margin for its jitter,
// the ticks between two sends, the frames waiting in the server's buffer, and what the interpolation holds back. Each
// part the client can stretch has a cap, and the whole cannot pass what is kept.
inline double longest_view_delay(double rttFloor, double rttVar, double between, double waiting, double kept) {
    const double jitter = std::clamp(2.0 * rttVar, 0.0, 8.0);
    return std::clamp(rttFloor + jitter + between + 2.0 + std::clamp(waiting, 0.0, 6.0) + 4.0, 0.0, kept);
}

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
