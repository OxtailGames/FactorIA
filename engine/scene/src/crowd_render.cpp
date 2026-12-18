#include "fa/scene/crowd_render.h"

#include <algorithm>

namespace fa {

void collect_crowd_instances(const World& world, std::vector<CrowdInstance>& out) {
    std::vector<Entity> owners = world.entities_with<Crowd>();
    std::sort(owners.begin(), owners.end(),
              [](Entity a, Entity b) { return a.index != b.index ? a.index < b.index : a.generation < b.generation; });
    for (Entity e : owners) {
        if (!world.active_in_hierarchy(e)) continue;
        const Crowd* crowd = world.get<Crowd>(e);
        if (!crowd) continue;
        const CrowdRuntime& rt = crowd->rt;
        const std::size_t n = std::min({rt.position.size(), rt.facing.size(), rt.phase.size(), rt.clipIndex.size(),
                                        rt.tint.size(), rt.tier.size(), rt.alive.size()});
        const bool prev = rt.prevPosition.size() == rt.position.size() && rt.prevFacing.size() == rt.facing.size();
        for (std::size_t i = 0; i < n; ++i) {
            if (!rt.alive[i] || rt.tier[i] == CrowdTier::Culled) continue;
            CrowdInstance inst;
            inst.crowd = e;
            inst.position = rt.position[i];
            inst.yaw = rt.facing[i];
            inst.clipIndex = rt.clipIndex[i];
            inst.clipTime = rt.phase[i];
            inst.tint = rt.tint[i];
            inst.tier = static_cast<std::uint8_t>(rt.tier[i]);
            if (prev) {
                inst.prevPosition = rt.prevPosition[i];
                inst.prevYaw = rt.prevFacing[i];
                inst.hasPrev = true;
            }
            out.push_back(inst);
        }
    }
}

}  // namespace fa
