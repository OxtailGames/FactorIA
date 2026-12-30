// The ProbeVolumes in mode realtime, as the world has them: which volumes light a frame (those of the baked file, with
// each realtime component's in its place), the placement of the ones no file gives (on a job), and what changed in the
// scene that makes their probes capture again.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_relief.h"
#include "fa/scene/probe_volume_world.h"
#include "probe_volume_live.h"
#include "render_internal.h"

namespace fa {
class World;
}

namespace fa::render {

// The volumes of a frame, for PvSystem::plan.
struct PvSet {
    const LightmapSetAsset* file = nullptr;  // the baked set of the scene, null without one
    std::vector<const ProbeVolumeData*> volumes;
    std::vector<std::uint8_t> live;  // per volume: its light is captured while the game runs
    std::vector<int> settle;         // per volume: captures until a probe is settled
    std::vector<float> bounce;       // per volume: what its captures see of its light, 1 for a baked one
    std::uint64_t serial = 0;        // a new one starts over
    std::uint64_t bake = 0;          // of the file
};

// What the captures of one live volume need.
struct PvLiveVolume {
    int probesPerFrame = 4, resolution = 16;
    float hysteresis = 0.9f, bounce = 1.0f, maxDistance = 30.0f;
    Json showTags = Json::array(), hideTags = Json::array();
};

class PvLive {
public:
    // `capable`: this GPU can capture; without it the realtime volumes light with their baked file, if they have one.
    // `exact` (a replay, a headless run): a placement is waited for. `reliefs`: whether a displaced mesh not made yet
    // is made now or placed flat and, once when it arrives, placed again.
    const PvSet& volumes(World& world, const LightmapSetAsset* file, bool capable, bool exact,
                         displacement::Wait reliefs);
    const PvSet& last() const { return set_; }
    const PvLiveVolume& settings(std::size_t volume) const { return settings_[volume]; }
    bool any() const { return anyLive_; }
    bool placing() const { return pending_ != nullptr; }
    // Waits for the placement under way: the next volumes() takes it.
    void finish();
    // What changed since the last call in the lights, the sky, the meshes (in the baked world's coordinates) and what the
    // captures are made with: a live volume's bounce and resolution, which reach everywhere. The meshes are walked when the world says something was written. A write of a MeshRenderer field through a mutable
    // reference says nothing: each other call compares the fields of the next kMeshSlice meshes (`exact`: of all).
    void changes(World& world, PvChanges& out, bool exact);
    static constexpr std::size_t kMeshSlice = 4096;
    void clear();

private:
    struct Volume {  // of a realtime component
        std::string id;
        std::uint64_t hash = 0;  // ProbeVolumeSpec::hash
        std::shared_ptr<const ProbeVolumeData>
            data;  // placed here; null while the file's is used or none is placed yet
        bool fromFile = false;
        float intensity = 1.0f, maxDistance = 30.0f;
    };
    struct Pending {
        std::vector<std::pair<std::string, std::shared_ptr<const ProbeVolumeData>>> placed;  // by id
        std::vector<std::string> messages;
    };

    void restart(World& world, const LightmapSetAsset* file, displacement::Wait reliefs);
    void take();
    bool fields_moved(const World& world, bool exact);

    PvSet set_;
    std::vector<PvLiveVolume> settings_;  // one per volume of set_, default for a baked one
    std::vector<Volume> live_;
    std::shared_ptr<Pending> pending_;
    jobs::Handle job_;
    bool anyLive_ = false;
    bool warned_ = false;      // the GPU cannot capture
    bool awaiting_ = false;    // live_ was made with a displaced mesh still flat
    std::string problem_;      // what collect_probe_volumes said last: warned once
    std::uint64_t scene_ = 0;  // of the components and the scene live_ was made for, 0 = none
    std::uint64_t key_ = 0;    // of what set_ holds
    std::uint64_t serial_ = 0;

    PvCauses lights_, sky_, meshes_, look_;
    PvCauses::List lightNow_, skyNow_, meshNow_, lookNow_;  // kept, so a frame allocates nothing
    std::uint64_t meshStamp_ = 0;                           // of the world's state the meshes were last read in
    std::vector<std::pair<Entity, std::uint64_t>> fields_;  // each mesh of that walk and the hash of its fields
    std::size_t cursor_ = 0;                                // the next of fields_ to compare
};

}  // namespace fa::render
