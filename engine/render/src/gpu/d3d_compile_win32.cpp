#include "gpu/d3d_compile_win32.h"

#include "fa/core/log.h"
#include "fa/core/thread_stack.h"

namespace fa::gpu {

namespace {

struct Call {
    D3dCompileFn compile;
    const char* source;
    SIZE_T size;
    const char* name;
    const char* entry;
    const char* target;
    UINT flags;
    ID3DBlob** code;
    ID3DBlob** messages;
};

// A function of its own, with nothing to destroy: MSVC allows no object with a destructor beside __try.
HRESULT guarded(const Call& c) {
#if defined(_MSC_VER)
    // Room for the system to hand the overflow to the handler below: with the one page a thread keeps by default, an
    // overflow that lands badly in it ends the process on the way there.
    ULONG kept = 64 * 1024;
    (void)SetThreadStackGuarantee(&kept);
    __try {
        return c.compile(c.source, c.size, c.name, nullptr, nullptr, c.entry, c.target, c.flags, 0, c.code, c.messages);
    } __except (GetExceptionCode() == EXCEPTION_STACK_OVERFLOW ? EXCEPTION_EXECUTE_HANDLER
                                                               : EXCEPTION_CONTINUE_SEARCH) {
        // The thread ends right after this, so its spent guard page needs no reset. What the compiler had allocated is lost.
        return kD3dCompileOverflow;
    }
#else
    return c.compile(c.source, c.size, c.name, nullptr, nullptr, c.entry, c.target, c.flags, 0, c.code, c.messages);
#endif
}

HRESULT on_own_thread(const Call& c, std::size_t stackBytes) {
    *c.code = nullptr;
    *c.messages = nullptr;
    HRESULT hr = E_FAIL;
    if (!run_on_thread_with_stack(stackBytes, [&] { hr = guarded(c); })) hr = guarded(c);
    if (hr == kD3dCompileOverflow) {
        *c.code = nullptr;
        *c.messages = nullptr;
    }
    return hr;
}

}  // namespace

HRESULT d3d_compile(D3dCompileFn compile, const std::string& source, const char* name, const char* entry,
                    const char* target, UINT flags, ID3DBlob** code, ID3DBlob** messages, std::size_t stackBytes) {
    Call call{compile, source.c_str(), source.size(), name, entry, target, flags, code, messages};
    HRESULT hr = on_own_thread(call, stackBytes);
    if (hr != kD3dCompileOverflow) return hr;
    // D3DCOMPILE_OPTIMIZATION_LEVEL3 is one of a field of two bits that mean nothing beside SKIP_OPTIMIZATION.
    call.flags = (flags & ~UINT(D3DCOMPILE_OPTIMIZATION_LEVEL3)) | D3DCOMPILE_SKIP_OPTIMIZATION;
    hr = on_own_thread(call, stackBytes);
    log(LogLevel::Warn, "render",
        hr == kD3dCompileOverflow ? std::string("the HLSL compiler ran out of stack on a ") + target +
                                        " shader, with and without its optimizer. Hint: make the shader simpler (fewer "
                                        "nested loops and calls)."
                                  : std::string("the HLSL compiler ran out of stack optimizing a ") + target +
                                        " shader; it was compiled without the optimizer.");
    return hr;
}

}  // namespace fa::gpu
