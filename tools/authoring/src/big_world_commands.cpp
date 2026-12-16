// The commands of the big worlds of M75 that write project files (docs/BIG_WORLDS.md): register_big_world_commands
// registers terrain.* (terrain3d_commands.cpp) and foliage.* (foliage_commands.cpp).
#include "authoring_internal.h"

namespace fa {

void register_big_world_commands(Engine& engine, Engine::Impl& I) {
    register_terrain3d_commands(engine, I);
    // terrain.apply_spline and terrain.remove_spline: spline_terrain_commands.cpp (M110)
    register_spline_terrain_commands(engine, I);
    // water.add_river, water.add_lake, water.add_ocean: water_commands.cpp (M109)
    register_water_commands_authoring(engine, I);
    // foliage.scatter, foliage.paint, foliage.clear, foliage.undo and foliage.redo: foliage_commands.cpp (M75-P6b)
    register_foliage_commands(engine, I);
    // terrain.from_map: terrain_from_map_commands.cpp (M112)
    register_terrain_from_map_commands(engine, I);
    // levels of detail: model.generate_lods lives in fa_tooling next to the model documents it edits (assets_model.cpp)
}

}  // namespace fa
