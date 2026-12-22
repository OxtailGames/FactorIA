#include "fa/scene/level_runtime.h"

#include "fa/scene/components.h"

namespace fa {

// A copy starts EMPTY (the state describes one entity's built cells), a move keeps it (the scene pool relocates components by
// moving them): the same rules as VoxelRuntimeSlot.
LevelRuntimeSlot::LevelRuntimeSlot() = default;
LevelRuntimeSlot::~LevelRuntimeSlot() = default;
LevelRuntimeSlot::LevelRuntimeSlot(const LevelRuntimeSlot&) {}
LevelRuntimeSlot& LevelRuntimeSlot::operator=(const LevelRuntimeSlot&) {
    state.reset();
    return *this;
}
LevelRuntimeSlot::LevelRuntimeSlot(LevelRuntimeSlot&&) noexcept = default;
LevelRuntimeSlot& LevelRuntimeSlot::operator=(LevelRuntimeSlot&&) noexcept = default;

}  // namespace fa
