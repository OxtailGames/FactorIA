// What vehicles leave behind, kept beside a World: skid marks and sprays of dust, water and snow, and the tracks drawn on
// tracked vehicles. Presentation only:
// no entity, never saved, not part of the state hash (World::clear forgets it, World::rebase moves it). The vehicle feel
// system (fa/runtime/vehicle_feel.h) writes it and the renderer draws it.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/particle_store.h"

namespace fa {

struct GroundMarkPoint {
    Vec3 left, right;  // the edges, relative to the mark's origin
    Vec3 normal;       // of the ground there
    Color color;       // the surface's mark colour, alpha already scaled by how hard the wheel slid
    double born = 0.0;
    bool first = false;  // starts a strip: nothing joins it to the point before
};

// A hidden mesh of the world's MeshStore: the strip a wheel is drawing, or a batch of strips a vehicle finished (one
// mesh and one draw call for many of them).
struct GroundMark {
    Entity owner, wheel;  // the vehicle and the wheel that drew it (a batch: of its first strip)
    std::string mesh;     // "" until it has two points
    std::string surface;
    Vec3 origin;
    float fadeSeconds = 0.0f;           // 0 = never fades
    bool open = true;                   // the wheel may still add to it
    bool batch = false;                 // finished strips are added to it
    bool dirty = false;                 // points changed since the mesh was built
    double oldest = 0.0, newest = 0.0;  // the first and last `born` of its points
    std::vector<GroundMarkPoint> points;
};

// The particles one wheel throws up from one surface. The emitter is not on any entity.
struct GroundSpray {
    Entity owner, wheel;
    std::string surface;
    Vec3 at;            // where it emits
    Vec3 aim{0, 1, 0};  // and which way it throws
    ParticleEmitter emitter;
    ParticleEmitterState state;
};

// The track drawn over one side of a tracked vehicle (Tracks.draw), laid over its wheels as they are now
// (engine/runtime/src/vehicle_tracks.cpp builds it, only when there is a renderer). In the vehicle's own space.
struct TrackBelt {
    Entity owner;           // the vehicle
    std::int32_t side = 0;  // 0 left, 1 right
    float travel = 0.0f;    // m it has run round, wrapped to one link
    std::string mesh;       // a hidden mesh of the whole track ("" with linkMesh)
    std::string linkMesh;   // one link, drawn at each of `links`
    std::vector<Mat4> links;
    std::vector<float> laid;  // positions and uvs of `mesh` as uploaded, so that a track at rest is not again
    std::string laidTexture;
    std::uint32_t teleports = 0;  // World::teleport_count of the owner at `now`
    MeshRenderer look;            // the colour of the links
    Mat4 now, before;             // the vehicle's pose at this step and the one before (motion vectors)
};

struct GroundFx {
    std::vector<std::unique_ptr<TrackBelt>> belts;
    std::vector<std::unique_ptr<GroundMark>> marks;  // oldest first
    std::vector<std::unique_ptr<GroundSpray>> sprays;
    double fadedAt = 0.0;  // the engine clock of the last rebuild of the fading marks

    void clear() {
        marks.clear();
        sprays.clear();
        belts.clear();
        fadedAt = 0.0;
    }
    // World::rebase: every position of the world loses `offset`.
    void shift(Vec3 offset) {
        for (auto& b : belts)
            for (int row = 0; row < 3; ++row) {
                const float by = row == 0 ? offset.x : row == 1 ? offset.y : offset.z;
                b->now.at(3, row) -= by;
                b->before.at(3, row) -= by;
            }
        for (auto& m : marks) m->origin -= offset;
        for (auto& s : sprays) {
            s->at -= offset;
            s->state.sim.shift(offset);
        }
    }
};

}  // namespace fa
