// The engine's ray tracing kernels (M79, inline ray query only), one blob per backend: the DXIL (D3D12, cs_6_5) and the SPIR-V
// (Vulkan, SPV_KHR_ray_query) DXC made from engine/render/shaders/rt/<name>.hlsl, and the MSL text (Metal, MSL 2.4) of the .metal
// twin, which the renderer compiles at run time. The blobs are in the generated headers engine/render/src/shaders/rt/<name>.rt.h
// (tools/shaders/compile_rt_shaders.sh; docs/design/ARCHITECTURE_RENDERING_RAYTRACING_SHADERS.md). A new kernel adds its header
// and one row to rt_kernels_table.h, which only rt_kernels.cpp (and a test) includes.
//
// A program holds the blobs it can run and no other: MSL on Apple's systems, DXIL on Windows, SPIR-V where the renderer has
// Vulkan. The other blobs of the table are empty there, which the effects read as "no code for this graphics backend".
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

std::span<const RtKernel> all_rt_kernels();
const RtKernel* find_rt_kernel(std::string_view name);

// Tests: a table in place of this system's (the render tests have every backend's blobs, for the devices they fake). Set
// before the first kernel is asked for.
void set_rt_kernels_for_test(std::span<const RtKernel> kernels);

}  // namespace fa::rt_kernels
