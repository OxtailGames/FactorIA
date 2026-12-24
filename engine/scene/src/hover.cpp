#include "fa/scene/hover.h"

#include <cmath>

#include "fa/scene/components.h"

namespace fa {

float hover_support(float gap, float height) {
    if (!(height > 1e-4f) || !std::isfinite(gap)) return 0.0f;
    return clamp(2.0f - gap / height, 0.0f, 2.0f);
}

float hover_slope_share(float slope, float maxSlope) {
    if (!std::isfinite(slope) || !(maxSlope > 0.0f)) return 0.0f;
    return clamp((1.5f * maxSlope - slope) / (0.5f * maxSlope), 0.0f, 1.0f);
}

float hover_seal_share(float open) { return 1.0f - 0.5f * clamp(std::isfinite(open) ? open : 1.0f, 0.0f, 1.0f); }

void hover_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world, bool part) {
    for (Entity e : world.entities()) {
        const HoverCushion* cushion = world.get<HoverCushion>(e);
        if (cushion) {
            const RigidBody3D* body = world.get<RigidBody3D>(e);
            if (!body || body->type != BodyType::Dynamic) {
                if (body || !part)
                    out.push_back(
                        {true, world.id_of(e), "HoverCushion needs a dynamic RigidBody3D to carry",
                         "Add a RigidBody3D of type \"dynamic\" (with the craft's mass) to the same entity."});
            } else if ((!(cushion->size.x > 0.0f) || !(cushion->size.y > 0.0f)) && !world.get<Collider3D>(e)) {
                out.push_back({false, world.id_of(e), "HoverCushion has no Collider3D to take its size from",
                               "Add a Collider3D, or set HoverCushion.size."});
            }
        }
        const Vehicle* v = world.get<Vehicle>(e);
        if (v && v->kind == VehicleKind::Hovercraft && !cushion)
            out.push_back({false, world.id_of(e),
                           "Vehicle of kind hovercraft has no HoverCushion, so it does not hover",
                           "Add a HoverCushion to the same entity (vehicle.create does)."});
    }
}

void register_hover_components(TypeRegistry& r, FeatureSet fs) {
    if (!feature_on(fs, Feature::Physics3D)) return;
    r.add<HoverCushion>(
         "HoverCushion",
         "The air cushion of a hovercraft, on the entity with a dynamic RigidBody3D: it carries the body `height` over "
         "ground and water (waves too), leaks on steep ground and over edges, and slides with little friction. "
         "Propeller children with medium \"air\" push it (rudderArea steers); with a Vehicle of kind \"hovercraft\" "
         "they "
         "follow its pedals. docs/VEHICLES.md, \"Hovercraft\".",
         "3D")
        .field("lift", &HoverCushion::lift, "Input: the lift fan, 0 off (it settles on its hull) to 1.")
        .range(0, 1)
        .field("height", &HoverCushion::height,
               "Metres between the bottom of the cushion and what is under it at rest with lift 1: the skirt.")
        .range(0.02f, 20)
        .field("size", &HoverCushion::size, "Width and length of the cushion, m. 0 = the footprint of the Collider3D.")
        .field("offset", &HoverCushion::offset,
               "The middle of the cushion's bottom from the middle of the Collider3D's bottom face, m in the entity's "
               "axes.")
        .field("damping", &HoverCushion::damping, "Damping ratio of the bounce: 0 bounces for ever, 1 settles at once.")
        .range(0, 3)
        .field("maxSlope", &HoverCushion::maxSlope,
               "Degrees of ground it still holds its air over; from 1.5 times that it holds none.")
        .range(1, 60)
        .field("spinUp", &HoverCushion::spinUp, "Seconds the cushion takes to fill. 0 = at once.")
        .range(0, 60)
        .field("sideDrag", &HoverCushion::sideDrag, "Share of its sideways speed it loses a second.")
        .range(0, 20)
        .field("yawDamping", &HoverCushion::yawDamping, "Share of its turning it loses a second.")
        .range(0, 20)
        .field("inflation", &HoverCushion::inflation, "State: how full the cushion is, 0..1.")
        .read_only()
        .field("gap", &HoverCushion::gap, "State: mean metres under the cushion's points in the last step.")
        .read_only()
        .field("overWater", &HoverCushion::overWater, "State: most of the cushion is over water.")
        .read_only();
}

}  // namespace fa
