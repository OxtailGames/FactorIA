// D3DCompile, called so that it cannot take the process down.
//
// d3dcompiler_47's optimizer is recursive and has no limit of its own: on some programs (a custom material whose lighting() reads
// shadows inside its light loop) it overflows the stack of the thread that called it, which ends the process. A shader is something a
// project writes, so no text may do that. The compile therefore runs on a thread of its own with a big stack; when even that one
// overflows, the overflow stops there and the text is compiled again without the optimizer (the driver optimizes the bytecode anyway).
#pragma once

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <d3dcompiler.h>  // the types and the D3DCOMPILE_* values only: the callers load D3DCompile themselves

#include <string>

namespace fa::gpu {

using D3dCompileFn = HRESULT(WINAPI*)(LPCVOID, SIZE_T, LPCSTR, const D3D_SHADER_MACRO*, ID3DInclude*, LPCSTR, LPCSTR,
                                      UINT, UINT, ID3DBlob**, ID3DBlob**);

// What d3d_compile returns when the compiler overflowed its stack with the optimizer and without it.
inline constexpr HRESULT kD3dCompileOverflow = HRESULT(0x800703E9L);  // HRESULT_FROM_WIN32(ERROR_STACK_OVERFLOW)

// `compile` (D3DCompile) of `source`, on a thread with `stackBytes` of stack. Its result, code and messages are D3DCompile's own; `code`
// and `messages` are null when it gave none.
HRESULT d3d_compile(D3dCompileFn compile, const std::string& source, const char* name, const char* entry,
                    const char* target, UINT flags, ID3DBlob** code, ID3DBlob** messages,
                    std::size_t stackBytes = std::size_t(64) * 1024 * 1024);

}  // namespace fa::gpu
