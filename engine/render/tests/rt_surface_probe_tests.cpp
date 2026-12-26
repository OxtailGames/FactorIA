// What a ray hit reads (M125; docs/design/ARCHITECTURE_RT_SURFACE.md): the rt_surface_probe kernel run for real on a Mac
// whose GPU traces rays, through the SokolDevice, and compared per pixel with the CPU ray caster of
// rt_surface_probe_harness.h. Vulkan and D3D12 run the same comparison from their ray tracing files.
#include <doctest.h>

#if defined(__APPLE__)

#include <memory>
#include <string>

#include "gpu/sokol_device.h"
#include "rt_surface_probe_harness.h"
#include "test_util.h"

TEST_CASE("rt surfaces: every attribute a hit reads matches the CPU ray caster (Metal)") {
    auto& g = fa::test::gfx();
    if (!g.ok) {
        MESSAGE("skipped: no GPU here (", g.error, ")");
        return;
    }
    using namespace fa::gpu;
    if (built_sokol_backend() != Backend::Metal) {
        MESSAGE("skipped: the sokol backend of this build is ", backend_name(built_sokol_backend()));
        return;
    }
    auto made = make_device(built_sokol_backend());
    REQUIRE_MESSAGE(made, (made ? "" : made.error().message));
    std::unique_ptr<Device> dev = std::move(made.value());
    std::string why;
    if (!dev->ray_tracing_status(&why) || !dev->texture_table_supported(&why)) {
        MESSAGE("skipped: ", why);
        return;
    }
    fa::test::surface_probe::check(*dev);
}

#endif
