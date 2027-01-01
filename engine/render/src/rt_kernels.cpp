#include "rt_kernels.h"

#if FA_RT_KERNELS_AVAILABLE
#if defined(__APPLE__)
#define FA_RT_WITH_MSL 1
#else
#define FA_RT_WITH_MSL 0
#endif
#if defined(_WIN32)
#define FA_RT_WITH_DXIL 1
#else
#define FA_RT_WITH_DXIL 0
#endif
// The OpenGL players of Linux and Android are built without it, and OpenGL has no ray queries; the Vulkan players compile
// this file again with it (engine/render/CMakeLists.txt).
#if defined(FA_RENDER_VULKAN)
#define FA_RT_WITH_SPIRV 1
#else
#define FA_RT_WITH_SPIRV 0
#endif
#include "rt_kernels_table.h"
#endif

namespace fa::rt_kernels {

namespace {
std::span<const RtKernel> g_testKernels;
}

std::span<const RtKernel> all_rt_kernels() {
    if (!g_testKernels.empty()) return g_testKernels;
#if FA_RT_KERNELS_AVAILABLE
    return kernel_table();
#else
    return {};
#endif
}

const RtKernel* find_rt_kernel(std::string_view name) {
    for (const RtKernel& k : all_rt_kernels())
        if (k.name == name) return &k;
    return nullptr;
}

void set_rt_kernels_for_test(std::span<const RtKernel> kernels) { g_testKernels = kernels; }

}  // namespace fa::rt_kernels
