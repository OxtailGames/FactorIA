// The ProbeVolume components of a world, read and checked: what the lightmap bake places and lights, and what the commands
// that show a volume need (fa/scene/probe_volume.h does the placing and the baking; this is the part that reads the scene).
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/probe_volume.h"

namespace fa {

class World;

struct ProbeVolumeSpec {
    std::string id;            // of the entity
    ProbePlacement placement;  // without triangles: the caller adds those of `receivers`
    ProbeVolumeBakeSettings bake;
    float intensity = 1.0f;
    std::vector<float> hours;            // sorted, distinct, 0 to under 24; empty = the light as it is now
    std::vector<std::string> receivers;  // ids of the static meshes that receive this volume's light, sorted
    std::uint64_t hash = 0;              // of what a bake of it depends on in the scene, lights and sky left out
};

// The active volumes, sorted by entity id. An error names the entity, the field and how to fix it: a bad number, more than
// kMaxProbeVolumes volumes, or hours in a world without a TimeOfDay.
// A receiver is an active MeshRenderer with receiveGI and contributeGI, not unlit, that no RigidBody3D other than a static
// one moves (on the entity or an ancestor), and that the volume's showTags / hideTags keep.
Result<std::vector<ProbeVolumeSpec>> collect_probe_volumes(World& world);

// The present values each baked volume is read with, one per entry of `volumes`: the component's intensity, the hour of the
// TimeOfDay and the sky of the scene settings (ambientLight, skyColor and horizonColor or environmentIntensity, whichever the
// bake used). A volume whose entity has no active ProbeVolume is not enabled. Cheap enough to call once a frame.
std::vector<ProbeVolumeRead> probe_volume_reads(World& world, const std::vector<ProbeVolumeData>& volumes);

}  // namespace fa
