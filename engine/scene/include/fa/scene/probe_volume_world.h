// The ProbeVolume components of a world, read and checked: what the lightmap bake places and lights, and what the commands
// that show a volume need (fa/scene/probe_volume.h does the placing and the baking; this is the part that reads the scene).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/mesh_relief.h"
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
// A displaced mesh not made yet counts as its flat one with Wait::Later (mesh_relief.h).
Result<std::vector<ProbeVolumeSpec>> collect_probe_volumes(World& world,
                                                           displacement::Wait wait = displacement::Wait::Block);

// The static geometry of the world as a bake of its volumes sees it, for a volume that is placed while the game runs:
// `scene` gets one mesh (world space; no lights, materials or atlases) for each static renderer that blocks or receives
// light, and `triangles[i]` the corners, three per triangle, of the receivers of volumes[i]. A mesh that cannot be read is
// left out. `volumes` are those of collect_probe_volumes.
void gather_probe_geometry(World& world, const std::vector<ProbeVolumeSpec>& volumes, BakeScene& scene,
                           std::vector<std::vector<Vec3>>& triangles,
                           displacement::Wait wait = displacement::Wait::Block);

// gather_probe_geometry in two steps, for a caller that keeps the main thread short. The first reads the world: for each
// renderer the bake sees its shared geometry and matrix, nothing copied. The second makes the triangles of that and may
// run on any thread.
struct ProbeGeometrySource {
    std::string id;                                  // of the entity
    std::shared_ptr<const MeshGeometry> mesh;        // this
    std::shared_ptr<const clusters::Source> relief;  // or this, of a displaced mesh
    Mat4 world;
    bool castsShadow = false;
};
std::vector<ProbeGeometrySource> probe_geometry_sources(World& world,
                                                        displacement::Wait wait = displacement::Wait::Block);
void expand_probe_geometry(const std::vector<ProbeGeometrySource>& sources, const std::vector<ProbeVolumeSpec>& volumes,
                           BakeScene& scene, std::vector<std::vector<Vec3>>& triangles);

// The sky tables probe_volume_reads has worked out, by what each was made of (source, colour space and the colours, or the
// baked sky times environmentIntensity). Whoever reads every frame keeps one: a frame in which no sky changed works out nothing.
// It holds what the last call used, so a sky that moves every frame does not grow it.
struct ProbeSkyCache {
    struct Entry {
        ProbeSkySource source = ProbeSkySource::None;
        bool linear = false;
        std::array<float, 27> key{};
        ProbeSkyTransfer transfer;
    };
    std::vector<Entry> entries;
    std::size_t computed = 0;  // tables worked out since the cache was made
};

// The present values each baked volume is read with, one per entry of `volumes`: the component's intensity, the hour of the
// TimeOfDay and the sky of the scene settings (ambientLight, skyColor and horizonColor or environmentIntensity, whichever the
// bake used). A volume whose entity has no active ProbeVolume is not enabled. With a `cache` it is cheap enough to call once a
// frame; without one, each call works the sky tables out again.
std::vector<ProbeVolumeRead> probe_volume_reads(World& world, const std::vector<ProbeVolumeData>& volumes,
                                                ProbeSkyCache* cache = nullptr);
std::vector<ProbeVolumeRead> probe_volume_reads(World& world, const std::vector<const ProbeVolumeData*>& volumes,
                                                ProbeSkyCache* cache = nullptr);

}  // namespace fa
