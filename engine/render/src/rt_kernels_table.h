// The table of the ray tracing kernels (rt_kernels.h), for the one file that holds it: define FA_RT_WITH_DXIL, FA_RT_WITH_SPIRV and
// FA_RT_WITH_MSL to 0 or 1 first. A blob that is left out is not referenced, so the linker drops it. Includes megabytes of
// generated text: never include it from a header.
#pragma once

#include "rt_kernels.h"
#include "shaders/rt/rt_ao.rt.h"
#include "shaders/rt/rt_ao_full.rt.h"
#include "shaders/rt/rt_bake.rt.h"
#include "shaders/rt/rt_gi.rt.h"
#include "shaders/rt/rt_gi_full.rt.h"
#include "shaders/rt/rt_gi_pixel.rt.h"
#include "shaders/rt/rt_gi_pixel_custom.rt.h"
#include "shaders/rt/rt_gi_pixel_full.rt.h"
#include "shaders/rt/rt_many_gather.rt.h"
#include "shaders/rt/rt_many_pack.rt.h"
#include "shaders/rt/rt_many_shade.rt.h"
#include "shaders/rt/rt_many_shade_full.rt.h"
#include "shaders/rt/rt_pathtrace.rt.h"
#include "shaders/rt/rt_pathtrace_full.rt.h"
#include "shaders/rt/rt_probe.rt.h"
#include "shaders/rt/rt_reflect.rt.h"
#include "shaders/rt/rt_reflect_custom.rt.h"
#include "shaders/rt/rt_reflect_full.rt.h"
#include "shaders/rt/rt_refract.rt.h"
#include "shaders/rt/rt_refract_full.rt.h"
#include "shaders/rt/rt_shadow.rt.h"
#include "shaders/rt/rt_shadow_full.rt.h"
#include "shaders/rt/rt_shadow_local.rt.h"
#include "shaders/rt/rt_shadow_local_full.rt.h"
#include "shaders/rt/rt_shadow_local_pack.rt.h"
#include "shaders/rt/rt_shadow_pack.rt.h"
#include "shaders/rt/rt_shadow_tint.rt.h"
#include "shaders/rt/rt_surface_probe.rt.h"

#if FA_RT_WITH_DXIL
#define FA_RT_DXIL(blob) std::span<const std::uint8_t>(blob)
#else
#define FA_RT_DXIL(blob) std::span<const std::uint8_t>()
#endif
#if FA_RT_WITH_SPIRV
#define FA_RT_SPIRV(blob) std::span<const std::uint8_t>(blob)
#else
#define FA_RT_SPIRV(blob) std::span<const std::uint8_t>()
#endif
#if FA_RT_WITH_MSL
#define FA_RT_MSL(blob) std::string_view(reinterpret_cast<const char*>(blob), sizeof(blob) - 1)
#else
#define FA_RT_MSL(blob) std::string_view()
#endif
#define FA_RT_KERNEL(name, k)                                                                                          \
    RtKernel {                                                                                                         \
        name, FA_RT_DXIL(k##Dxil), FA_RT_SPIRV(k##Spirv), FA_RT_MSL(k##Msl), k##DxcVersion, k##HlslSha256,             \
            k##MslSha256                                                                                               \
    }

namespace fa::rt_kernels {

// clang-format off
static std::span<const RtKernel> kernel_table() {
    static const RtKernel kernels[] = {
        FA_RT_KERNEL("rt_probe", kRtProbe),
        FA_RT_KERNEL("rt_reflect", kRtReflect),
        FA_RT_KERNEL("rt_shadow", kRtShadow),
        FA_RT_KERNEL("rt_shadow_pack", kRtShadowPack),
        FA_RT_KERNEL("rt_ao", kRtAo),
        FA_RT_KERNEL("rt_bake", kRtBake),
        FA_RT_KERNEL("rt_shadow_local", kRtShadowLocal),
        FA_RT_KERNEL("rt_shadow_local_pack", kRtShadowLocalPack),
        FA_RT_KERNEL("rt_shadow_tint", kRtShadowTint),
        FA_RT_KERNEL("rt_gi", kRtGi),
        FA_RT_KERNEL("rt_gi_pixel", kRtGiPixel),
        FA_RT_KERNEL("rt_refract", kRtRefract),
        FA_RT_KERNEL("rt_pathtrace", kRtPathtrace),
        // M125: shadows from hundreds of lights (rayTracing.localShadows "many").
        FA_RT_KERNEL("rt_many_gather", kRtManyGather),
        FA_RT_KERNEL("rt_many_shade", kRtManyShade),
        FA_RT_KERNEL("rt_many_pack", kRtManyPack),
        // No effect uses it: the tests read through it what a ray hit sees (M125).
        FA_RT_KERNEL("rt_surface_probe", kRtSurfaceProbe),
        // The `_full` twins: the same kernels reading the surfaces and textures at their hits (rayTracing.surfaces).
        FA_RT_KERNEL("rt_ao_full", kRtAoFull),
        FA_RT_KERNEL("rt_gi_full", kRtGiFull),
        FA_RT_KERNEL("rt_gi_pixel_full", kRtGiPixelFull),
        FA_RT_KERNEL("rt_pathtrace_full", kRtPathtraceFull),
        FA_RT_KERNEL("rt_reflect_full", kRtReflectFull),
        // The `_custom` twins: `_full` kernels that record the hits whose material's surface() runs there (rt_custom.hlsli).
        FA_RT_KERNEL("rt_gi_pixel_custom", kRtGiPixelCustom),
        FA_RT_KERNEL("rt_reflect_custom", kRtReflectCustom),
        FA_RT_KERNEL("rt_refract_full", kRtRefractFull),
        FA_RT_KERNEL("rt_shadow_full", kRtShadowFull),
        FA_RT_KERNEL("rt_shadow_local_full", kRtShadowLocalFull),
        FA_RT_KERNEL("rt_many_shade_full", kRtManyShadeFull),
    };
    return kernels;
}
// clang-format on

}  // namespace fa::rt_kernels
