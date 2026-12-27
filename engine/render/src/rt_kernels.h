// The engine's ray tracing kernels (M79, inline ray query only), one blob per backend: the DXIL (D3D12, cs_6_5) and the SPIR-V
// (Vulkan, SPV_KHR_ray_query) DXC made from engine/render/shaders/rt/<name>.hlsl, and the MSL text (Metal, MSL 2.4) of the .metal
// twin, which the renderer compiles at run time. The blobs are in the generated headers engine/render/src/shaders/rt/<name>.rt.h
// (tools/shaders/compile_rt_shaders.sh; docs/design/ARCHITECTURE_RENDERING_RAYTRACING_SHADERS.md). A new kernel adds its header here
// and one row to `all_rt_kernels()`.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string_view>

// A web build (Emscripten) has no ray tracing: WebGL2 has no ray queries and no compute. The kernel blobs (about 190 KB of SPIR-V and
// MSL in the wasm) are neither included nor linked there, `all_rt_kernels()` is empty and `find_rt_kernel` finds nothing, so the
// callers answer "not available on this platform" as they do for a device without ray tracing.
#if defined(__EMSCRIPTEN__)
#define FA_RT_KERNELS_AVAILABLE 0
#else
#define FA_RT_KERNELS_AVAILABLE 1
#endif

#if FA_RT_KERNELS_AVAILABLE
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
#endif

namespace fa::rt_kernels {

struct RtKernel {
    std::string_view name;                // "rt_probe": the file name, and the kernel function of the MSL
    std::span<const std::uint8_t> dxil;   // a DXBC container holding signed DXIL; entry point "main"
    std::span<const std::uint8_t> spirv;  // SPIR-V words (little endian bytes); entry point "main"
    std::string_view msl;                 // the Metal source text; the kernel function is `name`
    std::string_view dxcVersion;          // the DXC release that made the dxil and spirv blobs
    std::string_view hlslSha256;          // of the .hlsl they were made from
    std::string_view mslSha256;           // of the .metal the msl text is
};

// True when this build carries the ray tracing kernels (every platform but the web).
inline constexpr bool kAvailable = FA_RT_KERNELS_AVAILABLE != 0;

inline std::span<const RtKernel> all_rt_kernels() {
#if !FA_RT_KERNELS_AVAILABLE
    return {};
#else
    static const RtKernel kernels[] = {
        {"rt_probe", kRtProbeDxil, kRtProbeSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtProbeMsl), sizeof(kRtProbeMsl) - 1), kRtProbeDxcVersion,
         kRtProbeHlslSha256, kRtProbeMslSha256},
        {"rt_reflect", kRtReflectDxil, kRtReflectSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtReflectMsl), sizeof(kRtReflectMsl) - 1),
         kRtReflectDxcVersion, kRtReflectHlslSha256, kRtReflectMslSha256},
        {"rt_shadow", kRtShadowDxil, kRtShadowSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowMsl), sizeof(kRtShadowMsl) - 1), kRtShadowDxcVersion,
         kRtShadowHlslSha256, kRtShadowMslSha256},
        {"rt_shadow_pack", kRtShadowPackDxil, kRtShadowPackSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowPackMsl), sizeof(kRtShadowPackMsl) - 1),
         kRtShadowPackDxcVersion, kRtShadowPackHlslSha256, kRtShadowPackMslSha256},
        {"rt_ao", kRtAoDxil, kRtAoSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtAoMsl), sizeof(kRtAoMsl) - 1), kRtAoDxcVersion,
         kRtAoHlslSha256, kRtAoMslSha256},
        {"rt_bake", kRtBakeDxil, kRtBakeSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtBakeMsl), sizeof(kRtBakeMsl) - 1), kRtBakeDxcVersion,
         kRtBakeHlslSha256, kRtBakeMslSha256},
        {"rt_shadow_local", kRtShadowLocalDxil, kRtShadowLocalSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowLocalMsl), sizeof(kRtShadowLocalMsl) - 1),
         kRtShadowLocalDxcVersion, kRtShadowLocalHlslSha256, kRtShadowLocalMslSha256},
        {"rt_shadow_local_pack", kRtShadowLocalPackDxil, kRtShadowLocalPackSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowLocalPackMsl), sizeof(kRtShadowLocalPackMsl) - 1),
         kRtShadowLocalPackDxcVersion, kRtShadowLocalPackHlslSha256, kRtShadowLocalPackMslSha256},
        {"rt_shadow_tint", kRtShadowTintDxil, kRtShadowTintSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowTintMsl), sizeof(kRtShadowTintMsl) - 1),
         kRtShadowTintDxcVersion, kRtShadowTintHlslSha256, kRtShadowTintMslSha256},
        {"rt_gi", kRtGiDxil, kRtGiSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtGiMsl), sizeof(kRtGiMsl) - 1), kRtGiDxcVersion,
         kRtGiHlslSha256, kRtGiMslSha256},
        {"rt_gi_pixel", kRtGiPixelDxil, kRtGiPixelSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtGiPixelMsl), sizeof(kRtGiPixelMsl) - 1),
         kRtGiPixelDxcVersion, kRtGiPixelHlslSha256, kRtGiPixelMslSha256},
        {"rt_refract", kRtRefractDxil, kRtRefractSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtRefractMsl), sizeof(kRtRefractMsl) - 1),
         kRtRefractDxcVersion, kRtRefractHlslSha256, kRtRefractMslSha256},
        {"rt_pathtrace", kRtPathtraceDxil, kRtPathtraceSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtPathtraceMsl), sizeof(kRtPathtraceMsl) - 1),
         kRtPathtraceDxcVersion, kRtPathtraceHlslSha256, kRtPathtraceMslSha256},
        // M125: shadows from hundreds of lights (rayTracing.localShadows "many").
        {"rt_many_gather", kRtManyGatherDxil, kRtManyGatherSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtManyGatherMsl), sizeof(kRtManyGatherMsl) - 1),
         kRtManyGatherDxcVersion, kRtManyGatherHlslSha256, kRtManyGatherMslSha256},
        {"rt_many_shade", kRtManyShadeDxil, kRtManyShadeSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtManyShadeMsl), sizeof(kRtManyShadeMsl) - 1),
         kRtManyShadeDxcVersion, kRtManyShadeHlslSha256, kRtManyShadeMslSha256},
        {"rt_many_pack", kRtManyPackDxil, kRtManyPackSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtManyPackMsl), sizeof(kRtManyPackMsl) - 1),
         kRtManyPackDxcVersion, kRtManyPackHlslSha256, kRtManyPackMslSha256},
        // No effect uses it: the tests read through it what a ray hit sees (M125).
        {"rt_surface_probe", kRtSurfaceProbeDxil, kRtSurfaceProbeSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtSurfaceProbeMsl), sizeof(kRtSurfaceProbeMsl) - 1),
         kRtSurfaceProbeDxcVersion, kRtSurfaceProbeHlslSha256, kRtSurfaceProbeMslSha256},
        // The `_full` twins: the same kernels reading the surfaces and textures at their hits (rayTracing.surfaces).
        {"rt_ao_full", kRtAoFullDxil, kRtAoFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtAoFullMsl), sizeof(kRtAoFullMsl) - 1), kRtAoFullDxcVersion,
         kRtAoFullHlslSha256, kRtAoFullMslSha256},
        {"rt_gi_full", kRtGiFullDxil, kRtGiFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtGiFullMsl), sizeof(kRtGiFullMsl) - 1), kRtGiFullDxcVersion,
         kRtGiFullHlslSha256, kRtGiFullMslSha256},
        {"rt_gi_pixel_full", kRtGiPixelFullDxil, kRtGiPixelFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtGiPixelFullMsl), sizeof(kRtGiPixelFullMsl) - 1),
         kRtGiPixelFullDxcVersion, kRtGiPixelFullHlslSha256, kRtGiPixelFullMslSha256},
        {"rt_pathtrace_full", kRtPathtraceFullDxil, kRtPathtraceFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtPathtraceFullMsl), sizeof(kRtPathtraceFullMsl) - 1),
         kRtPathtraceFullDxcVersion, kRtPathtraceFullHlslSha256, kRtPathtraceFullMslSha256},
        {"rt_reflect_full", kRtReflectFullDxil, kRtReflectFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtReflectFullMsl), sizeof(kRtReflectFullMsl) - 1),
         kRtReflectFullDxcVersion, kRtReflectFullHlslSha256, kRtReflectFullMslSha256},
        // The `_custom` twins: `_full` kernels that record the hits whose material's surface() runs there (rt_custom.hlsli).
        {"rt_gi_pixel_custom", kRtGiPixelCustomDxil, kRtGiPixelCustomSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtGiPixelCustomMsl), sizeof(kRtGiPixelCustomMsl) - 1),
         kRtGiPixelCustomDxcVersion, kRtGiPixelCustomHlslSha256, kRtGiPixelCustomMslSha256},
        {"rt_reflect_custom", kRtReflectCustomDxil, kRtReflectCustomSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtReflectCustomMsl), sizeof(kRtReflectCustomMsl) - 1),
         kRtReflectCustomDxcVersion, kRtReflectCustomHlslSha256, kRtReflectCustomMslSha256},
        {"rt_refract_full", kRtRefractFullDxil, kRtRefractFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtRefractFullMsl), sizeof(kRtRefractFullMsl) - 1),
         kRtRefractFullDxcVersion, kRtRefractFullHlslSha256, kRtRefractFullMslSha256},
        {"rt_shadow_full", kRtShadowFullDxil, kRtShadowFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowFullMsl), sizeof(kRtShadowFullMsl) - 1),
         kRtShadowFullDxcVersion, kRtShadowFullHlslSha256, kRtShadowFullMslSha256},
        {"rt_shadow_local_full", kRtShadowLocalFullDxil, kRtShadowLocalFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtShadowLocalFullMsl), sizeof(kRtShadowLocalFullMsl) - 1),
         kRtShadowLocalFullDxcVersion, kRtShadowLocalFullHlslSha256, kRtShadowLocalFullMslSha256},
        {"rt_many_shade_full", kRtManyShadeFullDxil, kRtManyShadeFullSpirv,
         std::string_view(reinterpret_cast<const char*>(kRtManyShadeFullMsl), sizeof(kRtManyShadeFullMsl) - 1),
         kRtManyShadeFullDxcVersion, kRtManyShadeFullHlslSha256, kRtManyShadeFullMslSha256},
    };
    return kernels;
#endif
}

inline const RtKernel* find_rt_kernel(std::string_view name) {
    for (const RtKernel& k : all_rt_kernels())
        if (k.name == name) return &k;
    return nullptr;
}

}  // namespace fa::rt_kernels
