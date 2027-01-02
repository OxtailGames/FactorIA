// Which probes of the volumes in mode realtime are captured in a frame, and what of the scene changed for them. Pure:
// no scene and no GPU here (renderer_pv_live reads the world, renderer_pv_capture draws).
#pragma once

#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

#include "fa/core/math.h"

namespace fa::render {

// The captures after which a probe counts as settled: what a change leaves of the old value is then under 1/64
// (hysteresis 0.9: 40). The last of them replaces the old value, so nothing of it stays. Between 1 and 200.
int probe_settle_captures(float hysteresis);

struct PvEye {
    Vec3 at, forward{0, 0, -1};
};

struct PvPick {
    int slot = 0;
    bool replace = false;  // never captured, or its last capture: it replaces the block instead of blending with it
};

// One entry per block of the pool. A probe is pending while it has captures left; with none pending nothing is picked.
class PvCaptureQueue {
public:
    void reset(int pool);
    // Block `slot` holds probe `at` now: never captured.
    void put(int slot, Vec3 at, int settle);
    void drop(int slot);
    // Everything captured has to be captured `settle` times again; the probes inside the box [lo, hi] go first.
    void changed(Vec3 lo, Vec3 hi);
    void changed_everywhere();
    // Up to `budget` pending probes: never captured (those of `urgent` first), then seen and near an eye, then those a
    // change is near, then the rest; within each the one waiting longest, then the nearest, then the lower slot.
    // With more pending than the budget, a quarter of it (a budget under 4: one pick of every 4th call) goes first to
    // whoever has waited longest, whatever its place in that order, ties by slot: with a change every frame the better
    // places never run dry. While no probe is new, each pending one is captured within ceil(pending / (budget / 4))
    // calls, or 4 * pending calls with a budget under 4.
    void pick(const std::vector<PvEye>& eyes, const std::vector<int>& urgent, int budget, std::vector<PvPick>& out);
    void done(int slot);  // a capture of this block was drawn
    int pending() const { return pending_; }
    int fresh() const { return fresh_; }  // blocks never captured
    std::uint64_t captures() const { return serial_; }
    bool used(int slot) const {
        return slot >= 0 && std::size_t(slot) < slots_.size() && slots_[std::size_t(slot)].used;
    }
    Vec3 at(int slot) const { return slots_[std::size_t(slot)].at; }

    // A probe is near an eye within this many metres, and seen unless it is behind the eye and farther than kBeside.
    static constexpr float kNear = 20.0f, kBeside = 4.0f;

private:
    struct Slot {
        Vec3 at;
        std::uint64_t serial = 0;  // of its last capture, 0 = never
        std::int16_t left = 0, settle = 1;
        bool used = false, nearChange = false;
    };
    void again(Slot& s);
    std::vector<Slot> slots_;
    std::uint64_t serial_ = 0;
    int pending_ = 0, fresh_ = 0;
    std::uint32_t turn_ = 0;  // the calls with a budget under 4
};

// Something whose change makes probes capture again. `global`: it reaches everywhere (a directional light).
struct PvCause {
    std::uint64_t hash = 0;
    Vec3 lo, hi;
    bool global = false;
};

struct PvChanges {
    bool everywhere = false;
    std::vector<std::pair<Vec3, Vec3>> boxes;
    bool any() const { return everywhere || !boxes.empty(); }
};

// Remembers the causes of one kind (lights, meshes) by key and says what changed since the last call: a new, gone or
// different one gives its box, old and new. The first call remembers and reports nothing.
class PvCauses {
public:
    using List = std::vector<std::pair<std::uint64_t, PvCause>>;  // key and cause, keys unique, any order
    // Sorts `now`, keeps it and leaves the list of the call before in it, so a caller that keeps one allocates nothing.
    void update(List& now, PvChanges& out);
    void clear();

private:
    List last_;
    bool started_ = false;
};

}  // namespace fa::render
