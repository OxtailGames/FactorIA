// gpu::d3d_compile (src/gpu/d3d_compile_win32.h): a compiler that overflows its stack does not end the process.
#include <doctest.h>

#include <string>
#include <vector>

#include "gpu/d3d_compile_win32.h"

using namespace fa;

namespace {

std::vector<UINT> g_flags;  // the flags of each call of a fake compiler, in order

HRESULT WINAPI refuses(LPCVOID, SIZE_T, LPCSTR, const D3D_SHADER_MACRO*, ID3DInclude*, LPCSTR, LPCSTR, UINT flags, UINT,
                       ID3DBlob**, ID3DBlob**) {
    g_flags.push_back(flags);
    return E_INVALIDARG;
}

#if defined(_MSC_VER)
int g_depth = 0;
volatile int g_floor =
    -1;  // never reached; volatile, so the compiler neither proves the recursion endless nor drops it

__declspec(noinline) int bottomless(int depth) {
    if (depth == g_floor) return 0;
    volatile char frame[4096];
    frame[depth % 4096] = char(depth & 0x7f);
    g_depth = depth;
    return bottomless(depth + 1) + frame[depth % 4096];
}

HRESULT WINAPI overflows_optimizing(LPCVOID, SIZE_T, LPCSTR, const D3D_SHADER_MACRO*, ID3DInclude*, LPCSTR, LPCSTR,
                                    UINT flags, UINT, ID3DBlob**, ID3DBlob**) {
    g_flags.push_back(flags);
    if (flags & D3DCOMPILE_SKIP_OPTIMIZATION) return S_OK;
    return bottomless(0) == 7 ? S_OK : S_FALSE;
}

HRESULT WINAPI overflows_always(LPCVOID, SIZE_T, LPCSTR, const D3D_SHADER_MACRO*, ID3DInclude*, LPCSTR, LPCSTR,
                                UINT flags, UINT, ID3DBlob**, ID3DBlob**) {
    g_flags.push_back(flags);
    return bottomless(0) == 7 ? S_OK : S_FALSE;
}
#endif

constexpr UINT kFlags = D3DCOMPILE_OPTIMIZATION_LEVEL3 | D3DCOMPILE_PREFER_FLOW_CONTROL;
constexpr std::size_t kSmallStack = std::size_t(1) * 1024 * 1024;

HRESULT run(gpu::D3dCompileFn fn) {
    g_flags.clear();
    ID3DBlob* code = nullptr;
    ID3DBlob* messages = nullptr;
    const HRESULT hr = gpu::d3d_compile(fn, "float4 main() : SV_Target { return 0; }", "test", "main", "ps_5_0", kFlags,
                                        &code, &messages, kSmallStack);
    CHECK(code == nullptr);
    CHECK(messages == nullptr);
    return hr;
}

}  // namespace

TEST_CASE("d3d compile: an answer of the compiler, good or bad, is given back as it is after one call") {
    CHECK(run(refuses) == E_INVALIDARG);
    REQUIRE(g_flags.size() == 1);
    CHECK(g_flags[0] == kFlags);
}

#if defined(_MSC_VER)
TEST_CASE("d3d compile: a program that overflows the optimizer is compiled again without it") {
    CHECK(run(overflows_optimizing) == S_OK);
    CHECK(g_depth > 100);
    REQUIRE(g_flags.size() == 2);
    CHECK((g_flags[1] & D3DCOMPILE_SKIP_OPTIMIZATION) != 0);
    CHECK((g_flags[1] & D3DCOMPILE_OPTIMIZATION_LEVEL3) == 0);
    CHECK((g_flags[1] & D3DCOMPILE_PREFER_FLOW_CONTROL) != 0);
}

TEST_CASE("d3d compile: a program that overflows it both ways is an error, not a crash") {
    CHECK(run(overflows_always) == gpu::kD3dCompileOverflow);
    CHECK(g_flags.size() == 2);
}
#endif
