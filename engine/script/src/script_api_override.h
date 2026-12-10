#pragma once
// Tests only: answers `data` instead of the embedded api.json while it lives (the web player built for size has none, which no
// native build can otherwise show). One at a time, on the thread that runs the tests. No QuickJS types, so a test can include it.
#include "fa/core/json.h"

namespace fa {

struct ApiDataOverride {
    explicit ApiDataOverride(Json data);
    ~ApiDataOverride();
    ApiDataOverride(const ApiDataOverride&) = delete;
    ApiDataOverride& operator=(const ApiDataOverride&) = delete;
};

}  // namespace fa
