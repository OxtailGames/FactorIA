// The test's handle on the simulated runtime: the library stays loaded for the whole process, so the script survives
// the engine closing it. FA_XR_FAKE_LIBRARY and FA_XR_FAKE_MANIFEST come from the build (fa_target_uses_xr_fake).
#pragma once

#include <doctest.h>

#include <filesystem>
#include <string>

#include "fa/core/fs.h"
#include "programs/xr_fake/fake_runtime.h"
#include "xr/xr_system.h"

namespace fa_xr_fake {

inline std::filesystem::path manifest() { return fa::fs::path_from_utf8(FA_XR_FAKE_MANIFEST); }

inline const Control& control() {
    static fa::Result<fa::xr::sys::Library> library =
        fa::xr::sys::Library::open(fa::fs::path_from_utf8(FA_XR_FAKE_LIBRARY), false);
    REQUIRE_MESSAGE(library.ok(), (library.ok() ? std::string() : library.error().to_string()));
    static const Control* table = [] {
        const auto get = reinterpret_cast<ControlFunction>(library->symbol(kControlSymbol));
        return get ? get() : nullptr;
    }();
    REQUIRE(table != nullptr);
    return *table;
}

}  // namespace fa_xr_fake
