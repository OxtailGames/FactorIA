// The render tests fake devices of every backend, so they need the blobs of every backend: a player holds only its system's
// (rt_kernels.h). Compiled into the test program, this table takes the place of the library's before any test runs.
#include "rt_kernels.h"

#if FA_RT_KERNELS_AVAILABLE
#define FA_RT_WITH_DXIL 1
#define FA_RT_WITH_SPIRV 1
#define FA_RT_WITH_MSL 1
#include "rt_kernels_table.h"

namespace {
const bool g_everyBackend = [] {
    fa::rt_kernels::set_rt_kernels_for_test(fa::rt_kernels::kernel_table());
    return true;
}();
}  // namespace
#endif
