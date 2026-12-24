// The SplineFollower system (fa/scene/spline.h, docs/SPLINES.md) and the curve cache the spline.* commands share with it.
//
// update_spline_followers() runs once per fixed step, right before physics.step (next to the tile rules). For every active entity
// with a SplineFollower it advances `distance` by speed * direction * dt along the curve of the entity `spline`, handles the end of
// the curve by `mode` (once: stop and set `playing` false; loop: wrap; pingPong: reflect the overshoot and reverse `direction`),
// and puts the entity at the place: its Transform is written, or, when it has a kinematic RigidBody3D / RigidBody2D, its
// velocity and angular velocity are set so the physics step carries it there (what stands on it is carried too).
// The first step a follower runs (a follower this runtime has not seen yet: a new entity, or any follower after a scene load,
// reload or hot reload, which clear the runtime) it takes `startDistance` as its distance, and puts the entity at its place by
// writing the Transform whatever it is (a teleport, so a kinematic body does not get a huge velocity). `distance` and `direction`
// are not saved in a scene file, so a loaded follower never keeps its place mid-path: it starts again from `startDistance`. The
// "seen" list is not reflected: it lives here.
// A follower whose spline is missing, has no Spline component or is the follower itself logs one warning and does nothing.
// Nothing here reads a clock or a random number: the same spline, speed and steps give the same places.
#pragma once

#include <cstdint>
#include <memory>
#include <unordered_map>

#include "fa/scene/spline.h"
#include "fa/scene/world.h"

namespace fa {

// What the follower system and the spline.* commands keep between calls (never serialized): the built curve of every spline entity
// they used (a curve at the maximum size is about 23 MB: built once per World::entity_revision of the entity, never copied) and
// the followers seen so far.
class SplineRuntime {
public:
    // The curve of the Spline of `spline`, built again when World::entity_revision(spline) changed since the last call. nullptr
    // when the entity is null, dead or has no Spline. The pointer stays valid until the next step() or clear() (a curve asked for in a step is not dropped during it, but an edit of the
    // spline builds a new one on the next call).
    const SplineCurve* curve(const World& world, Entity spline);

    // Spline curves held now, and how many times one was built (the tests look at both).
    std::size_t cached_curves() const { return curves_.size(); }
    std::uint64_t builds() const { return builds_; }
    std::size_t cached_bytes() const { return bytes_; }

    // Forgets every curve and every follower seen (a scene load calls it: the new scene's entities may reuse the ids and the
    // revisions of the old one's, and its followers start from `startDistance`).
    void clear();

    // At most this many curves (and kMaxBytes of curve tables) are kept; a curve nobody asked for during kIdleSteps follower
    // steps is dropped. To stay under the limits the one asked for longest ago goes first, but a curve asked for in the current
    // or the previous step never goes (more splines in use than fit are all kept: no building and dropping again and again).
    static constexpr std::size_t kMaxCurves = 64;
    static constexpr std::size_t kMaxBytes = 256u << 20;
    static constexpr std::uint64_t kIdleSteps = 600;
    // At most this many follower problems are logged per runtime.
    static constexpr int kMaxWarnings = 16;

private:
    friend void update_spline_followers(World& world, SplineRuntime& runtime, double dt);
    friend class EngineSnapshot;  // fa/runtime/snapshot.h
    struct Entry {
        std::uint64_t revision = 0;
        std::uint64_t used = 0;  // the step counter when it was asked for last
        std::size_t bytes = 0;
        std::unique_ptr<SplineCurve> curve;
    };
    struct FollowerSeen {
        std::uint64_t seen = 0;  // the step counter of the last step that saw the follower
        bool started = false;    // startDistance has been applied
        bool warned = false;
    };
    std::unordered_map<std::uint64_t, Entry> curves_;
    std::unordered_map<std::uint64_t, FollowerSeen> followers_;
    std::uint64_t step_ = 0;
    std::uint64_t builds_ = 0;
    int warnings_ = 0;
    std::size_t bytes_ = 0;  // the sum of curve_bytes() of curves_
    static std::size_t curve_bytes(const SplineCurve& c);
};

// One fixed step of every SplineFollower of `world`; `dt` is the simulated time of the step in seconds (> 0).
void update_spline_followers(World& world, SplineRuntime& runtime, double dt);

}  // namespace fa
