// The entities that stand on an anchor (RealAnchor; docs/XR_MIXED_REALITY.md, "Anchors").
#pragma once

#include "fa/platform/anchors.h"
#include "fa/platform/xr_types.h"
#include "fa/scene/world.h"

namespace fa {

// Once per step, before the physics sync: every entity with a RealAnchor takes its anchor's pose while it is tracked,
// and says its state. Everything it needs is in the world and its arguments.
void update_anchor_entities(World& world, const anchors::SetPtr& set, const xr::Tracking& tracking);

}  // namespace fa
