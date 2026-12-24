// A running game taken back to an earlier step (docs/REWIND.md). An EngineSnapshot holds everything that carries from one
// fixed step to the next: the entities and components (fa/scene/world_snapshot.h), the physics (fa/physics/snapshot.h),
// the scripts (fa/script/snapshot.h), the input and the UI's interaction state, the sounds that loop, and what the
// runtime itself keeps. Engine::capture fills one and Engine::restore applies it, both between two frames or between two
// fixed steps. engine/runtime/tests/test_snapshot_members.cpp fails when a member of the engine is added without saying
// what a restore does with it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>

namespace fa {

class ScriptImage;

// An image is valid only in the engine that captured it, while its scene runs and its scripts are not reloaded.
// Capturing into one that holds an earlier image reuses its memory.
class EngineSnapshot {
public:
    EngineSnapshot();
    ~EngineSnapshot();
    EngineSnapshot(EngineSnapshot&&) noexcept;
    EngineSnapshot& operator=(EngineSnapshot&&) noexcept;

    bool empty() const;          // nothing is captured in it (or the last capture into it failed)
    std::size_t bytes() const;   // the memory the captured state takes, approximately
    std::uint64_t step() const;  // the fixed step it was taken before (Engine::fixed_step)
    double time() const;         // World::time() then

    struct Data;  // src/snapshot.cpp

private:
    friend class Engine;
    friend const ScriptImage& snapshot_scripts(const EngineSnapshot&);
    std::unique_ptr<Data> data_;
};

struct RestoreOptions {
    // Keys, buttons, pads and touches, and the UI's focus, press and drag, as they were at the capture: what a replay
    // needs. False keeps those of this moment (a key let go since the capture stays up), for a game that turns time back.
    bool devices = true;
    // An input recording goes on (a correction of network prediction); otherwise it stops, for it no longer leads here.
    bool keepRecording = false;
};

}  // namespace fa
