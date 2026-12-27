// The ProbeVolume half of the lightmap bake job (lightmap_bake_job.h): what goes into the plan, and the phase that places the
// probes of each volume and bakes their light.
#pragma once

#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

#include "fa/render/lightmap_geometry.h"
#include "fa/scene/probe_volume.h"
#include "lightmap_bake_job.h"

namespace fa::lightmap_job {

// Reads the volumes of the world into the plan, with the lights and the sky of every hour they ask for. `lightIndex` says
// where in plan.lights the Light of an entity (Entity::bits) is, so a day can turn and dim the sun and the moon. Call once
// the lights and the sky of the plan are there.
Result<void> plan_probe_volumes(World& world, Plan& plan,
                                const std::unordered_map<std::uint64_t, std::size_t>& lightIndex);

struct VolumeBake {
    std::vector<ProbeVolumeData> volumes;
    std::uint64_t rays = 0;
};

// The triangles a bake with ProbeVolumes takes of a mesh: its lightmap geometry, or, where it cannot have one (more
// triangles than the unwrap takes, a TEXCOORD_1 that is no atlas), its plain triangles, without normals or UVs, and why in
// `noLightmap`. The error is the lightmap's where the mesh has no triangles to read either.
struct VolumeMeshGeometry {
    render::LightmapMeshGeometry geo;
    std::string noLightmap;
};
Result<VolumeMeshGeometry> volume_mesh_geometry(const std::string& mesh);

// Places and bakes the volumes of the plan against `scene` (its meshes are named by entity id). Progress goes from `from` to
// `to`. A volume that gets no probe is left out, with a warning. With `nothingElse` (the bake has no lightmap and no probe
// group) and no volume with a probe it is an error that says why each one is empty: the caller has written nothing yet.
Result<VolumeBake> bake_probe_volumes(const Plan& plan, const BakeScene& scene, const ReportFn& report, double from,
                                      double to, std::uint64_t raysBefore, std::vector<std::string>& warnings,
                                      bool nothingElse);

// What a bake of the plan would place in its volumes, without tracing a ray (the probes.preview command): per volume the
// bricks and probes by level, the bytes of the file, the most rays the bake may trace and the warnings.
Result<Json> preview_probe_volumes(const Plan& plan);

// What the result of a bake says about its volumes.
Json probe_volumes_json(const std::vector<ProbeVolumeData>& volumes);

}  // namespace fa::lightmap_job
