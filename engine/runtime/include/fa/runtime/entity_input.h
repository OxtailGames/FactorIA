// Which devices the C++ components of an entity read: this machine's, or in a network session those of the player that
// owns the entity (Networked::owner; docs/design/NETWORK_PREDICTION.md).
#pragma once

#include "fa/core/types.h"

namespace fa {

class Input;

class EntityInputs {
public:
    using Resolve = const Input& (*)(void* context, Entity e, const Input& local);

    EntityInputs(const Input& local) : local_(local) {}  // NOLINT: every entity reads `local`
    EntityInputs(const Input& local, Resolve resolve, void* context)
        : local_(local), resolve_(resolve), context_(context) {}

    const Input& of(Entity e) const { return resolve_ ? resolve_(context_, e, local_) : local_; }
    const Input& local() const { return local_; }

private:
    const Input& local_;
    Resolve resolve_ = nullptr;
    void* context_ = nullptr;
};

}  // namespace fa
