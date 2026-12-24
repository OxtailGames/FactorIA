// What a nav.createGrid / nav.flowField object of a script points at: the only C++ memory a script object owns. With the
// heap arena on (fa/script/snapshot.h) the handles are also listed here, so that a snapshot can keep one alive past its
// finalizer (a restore brings the object, and its pointer, back) and put the grid's and field's contents back.
#pragma once

#include <memory>
#include <unordered_map>

#include "fa/physics/nav.h"

namespace fa {

struct NavRegistry;

struct NavHandle {
    std::shared_ptr<NavCostGrid> grid;
    std::shared_ptr<NavFlowField> field;
    NavRegistry* registry = nullptr;  // null: the finalizer deletes the handle (no arena)
};

struct NavRegistry {
    std::unordered_map<NavHandle*, std::shared_ptr<NavHandle>> live;  // the handles of the objects in the heap
};

}  // namespace fa
