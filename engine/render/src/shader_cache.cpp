#include "shader_cache.h"

#include <chrono>
#include <cmath>
#include <cstring>
#include <string>
#include <string_view>
#include <utility>

#include "fa/core/dll_search.h"
#include "fa/core/engine_version.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "gpu/d3d12_device.h"
#include "gpu/device.h"

#if defined(SOKOL_D3D11)
#include "gpu/d3d_compile_win32.h"  // D3DCompile itself is loaded below
#endif

namespace stdfs = std::filesystem;

namespace fa::render {

namespace {

ShaderBuildStats g_stats;
// Whether the engine compiles and caches the shader stages itself: on the Windows build (D3D11 and D3D12 both take
// bytecode from it),
// answered by the build, not by the last program made, so a report before the first shader is right too.
bool engine_caches_here() {
#if defined(SOKOL_D3D11)
    return true;
#else
    return false;
#endif
}

#if defined(SOKOL_D3D11)
// D3DCompile is loaded from d3dcompiler_47.dll (no import library, no header of the compiler needed), from System32 only
// (fa/core/dll_search.h): a copy next to the game or in the current folder is never used.
// The flags the engine compiles with: the ones sokol_gfx uses for D3D11 when shader_debugging is off, plus
// PREFER_FLOW_CONTROL: without
// it d3dcompiler_47 flattens the branches of the 3D lighting into one straight line and, on some programs (a custom material
// whose lighting() walks the lights and then reads the shadow of one), recurses until its stack overflows and the process
// dies (fxc /O3 crashes the same way; /Gfp is this flag). It is not enough for every program: gpu::d3d_compile stops the overflows
// that remain. The cache key names them.
constexpr UINT kCompileFlags =
    D3DCOMPILE_PACK_MATRIX_COLUMN_MAJOR | D3DCOMPILE_OPTIMIZATION_LEVEL3 | D3DCOMPILE_PREFER_FLOW_CONTROL;
constexpr const char* kCompileFlagsText = "column_major+O3+flow";

constexpr const char* kCompilerOverflow = "D3DCompile ran out of stack";

bool d3d_compile_stage(const gpu::ShaderFunction& fn, std::vector<std::uint8_t>& out, std::string& error) {
    static std::string loadError;
    static HMODULE dll = static_cast<HMODULE>(load_system_library("d3dcompiler_47.dll", &loadError));
    static gpu::D3dCompileFn compile =
        dll ? reinterpret_cast<gpu::D3dCompileFn>(reinterpret_cast<void*>(GetProcAddress(dll, "D3DCompile"))) : nullptr;
    if (!compile) {
        // One sentence per literal, so the formatter never cuts a phrase ("Windows N or KN edition") in two.
        error = dll ? "d3dcompiler_47.dll has no D3DCompile"
                    : loadError + " (hint: d3dcompiler_47.dll is part of Windows 10 and later, in System32; "
                                  "a copy next to the program is not used. "
                                  "Run Windows Update, or `sfc /scannow` to repair the system files; "
                                  "a Windows N or KN edition needs the Media Feature Pack, "
                                  "and Server Core a Windows Update)";
        return false;
    }
    ID3DBlob* code = nullptr;
    ID3DBlob* messages = nullptr;
    const HRESULT hr = gpu::d3d_compile(compile, fn.source, fn.d3d11Filepath, fn.entry ? fn.entry : "main",
                                        fn.d3d11Target, kCompileFlags, &code, &messages);
    if (messages)
        messages
            ->Release();  // warnings: the device shows them when it compiles; here a failure falls back to the device, which reports it
    if (FAILED(hr) || !code) {
        if (code) code->Release();
        error = hr == gpu::kD3dCompileOverflow ? kCompilerOverflow : "D3DCompile failed";
        return false;
    }
    const auto* p = static_cast<const std::uint8_t*>(code->GetBufferPointer());
    out.assign(p, p + code->GetBufferSize());
    code->Release();
    return !out.empty();
}
#endif

// Vulkan: a stage given as text is SPIR-V in base64 (a custom material's spirv_vk twin); it becomes the bytecode the
// device takes. False when a stage is not base64 of a whole number of 32-bit words: the backend then gets the desc as
// it is and reports the stage.
bool decode_spirv_stages(gpu::ShaderDesc& copy, std::vector<std::uint8_t> (&bytes)[3]) {
    gpu::ShaderFunction* const fns[3] = {&copy.vertexFunc, &copy.fragmentFunc, &copy.computeFunc};
    for (int i = 0; i < 3; ++i) {
        gpu::ShaderFunction& fn = *fns[i];
        if (fn.bytecode.ptr || !fn.source) continue;  // given as bytecode already, or no such stage
        // base64_decode skips what is outside the alphabet, so text (GLSL given where the SPIR-V twin belongs) would
        // decode to garbage: such a stage is rejected here.
        const std::string_view text(fn.source);
        const bool alphabet =
            text.find_first_not_of("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/-_= \t\r\n") ==
            std::string_view::npos;
        const std::vector<unsigned char> decoded = alphabet ? base64_decode(text) : std::vector<unsigned char>();
        if (decoded.empty() || decoded.size() % 4 != 0) {
            log(LogLevel::Error, "render",
                std::string("Vulkan shader stage ") +
                    (i == 0   ? "vertex"
                     : i == 1 ? "fragment"
                              : "compute") +
                    " is not base64 SPIR-V: the shader has no spirv_vk twin (it was given GLSL or other text). "
                    "Regenerate the header with tools/shaders/compile_shaders.sh (a custom material needs its "
                    "spirv_vk source).");
            return false;
        }
        bytes[i].assign(decoded.begin(), decoded.end());
        fn.bytecode = {bytes[i].data(), bytes[i].size()};
        fn.source = nullptr;
    }
    return true;
}

}  // namespace

Json ShaderBuildStats::to_json(const char* backend) const {
    Json j = Json::object();
    j["backend"] = backend;
    // The backend of that name (the build's sokol one when the name is none of the engine's).
    gpu::Backend named = gpu::built_sokol_backend();
    for (int b = 0; b <= int(gpu::Backend::Recording); ++b)
        if (std::string_view(gpu::backend_name(gpu::Backend(b))) == (backend ? backend : "")) named = gpu::Backend(b);
    j["cache"] = shader_cache_mode(named);
    j["programs"] = programs;
    j["createMs"] = std::round(createMs * 10.0) / 10.0;
    if (stages > 0 || engine_caches_here()) {
        j["stages"] = stages;
        j["cacheHits"] = cacheHits;
        j["cacheMisses"] = cacheMisses;
        j["cacheStale"] = cacheStale;
        j["cacheDamaged"] = cacheDamaged;
        j["cacheStored"] = cacheStored;
        j["cacheStoreFailed"] = cacheStoreFailed;
    }
    if (named == gpu::Backend::D3d12) {
        // The D3D12 devices' on-disk PSO cache (an ID3D12PipelineLibrary per device, gpu/d3d12_pipelines_win32.cpp).
        const gpu::D3d12PipelineCacheTotals t = gpu::d3d12_pipeline_cache_totals();
        Json p = Json::object();
        const stdfs::path file = gpu::d3d12_pipeline_cache_file();
        p["file"] = file.empty() ? std::string() : fs::path_to_utf8(file);
        p["hits"] = t.libraryHits;
        p["misses"] = t.libraryMisses;
        p["filesLoaded"] = t.filesLoaded;
        p["stored"] = t.filesStored;
        p["discarded"] = t.filesDiscarded;
        p["storeFailed"] = t.storeFailed;
        p["trimmed"] = t.filesTrimmed;
        j["pipelineCache"] = std::move(p);
    }
    return j;
}

std::string shader_cache_file_name(std::string_view stage, std::string_view keyHash) {
    std::string name = "shader-";
    for (char c : stage) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9');
        name += ok ? c : '_';
        if (name.size() >= 16) break;
    }
    name += "-";
    for (char c : keyHash.substr(0, 16)) name += ((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')) ? c : '_';
    return name;
}

bool cached_stage_bytecode(const stdfs::path& cacheDir, std::string_view keyBase, std::string_view stage,
                           const gpu::ShaderFunction& fn, const StageCompiler& compile, std::vector<std::uint8_t>& out,
                           ShaderBuildStats& stats) {
    ++stats.stages;
    Sha256 h;
    h.update(fn.source ? std::string_view(fn.source) : std::string_view());
    h.update(std::string_view("\0", 1));
    h.update(fn.entry ? std::string_view(fn.entry) : std::string_view());
    h.update(std::string_view("\0", 1));
    h.update(fn.d3d11Target ? std::string_view(fn.d3d11Target) : std::string_view());
    const std::string key = std::string(keyBase) + "|src:" + h.finish_hex();
    const BlobCache cache(cacheDir, key);
    const std::string name = shader_cache_file_name(stage, sha256_hex(key));
    const BlobCache::Status status = cache.load(name, out);
    if (status == BlobCache::Status::Hit) {
        ++stats.cacheHits;
        return true;
    }
    if (status == BlobCache::Status::Stale)
        ++stats.cacheStale;
    else if (status == BlobCache::Status::Damaged)
        ++stats.cacheDamaged;
    else
        ++stats.cacheMisses;
    std::string error;
    if (!compile(fn, out, error)) {
        out.clear();
        return false;
    }
    if (cache.enabled()) {
        if (auto stored = cache.store(name, out); stored.ok()) {
            ++stats.cacheStored;
        } else {
            ++stats.cacheStoreFailed;
            FA_WARN("cache", "{}", stored.error().to_string());
        }
    }
    return true;
}

bool metal_out_of_line(std::string_view source, std::string_view function, std::string& out) {
    constexpr std::string_view forced = "static inline __attribute__((always_inline))";
    const std::string head = " " + std::string(function) + "(";
    for (std::size_t at = source.find(forced); at != std::string_view::npos; at = source.find(forced, at + 1)) {
        const std::size_t line = source.find('\n', at);
        if (line == std::string_view::npos) break;
        const std::size_t end = source.find('\n', line + 1);
        const std::string_view declaration =
            source.substr(line + 1, end == std::string_view::npos ? end : end - line - 1);
        const std::size_t name = declaration.find(head);
        if (name == std::string_view::npos || declaration.find('(') != name + head.size() - 1) continue;
        out = std::string(source.substr(0, at));
        out += "static __attribute__((noinline))";
        out += source.substr(at + forced.size());
        return true;
    }
    return false;
}

gpu::Shader make_shader_via(gpu::Backend backend, const gpu::ShaderDesc& desc, const char* label,
                            const std::function<gpu::Shader(const gpu::ShaderDesc* prepared)>& make) {
    const auto start = std::chrono::steady_clock::now();
    gpu::Shader shader{};
#if defined(SOKOL_D3D11)
    // D3D11 and D3D12: the engine compiles every stage with its own flags (kCompileFlags), through the disk cache when
    // there is a cache folder and directly when there is none; the backend compiles a stage only when this fails, and
    // reports why. D3D12 compiles to shader model 5.1 (register spaces), so its stages have targets of their own and
    // keys of their own.
    const bool d3d12 = backend == gpu::Backend::D3d12;
    if (backend == gpu::Backend::D3d11 || d3d12) {
        // The cache files are named by content: a program under another label (a material's mesh and mesh_skin, two
        // materials with the same twin) reads the bytecode the first one stored.
        (void)label;
        const bool cached = !fs::cache_dir().empty();
        const std::string keyBase =
            std::string(d3d12 ? "d3d12|" : "d3d11|") + FA_ENGINE_VERSION + "|" + kCompileFlagsText;
        gpu::ShaderDesc copy = desc;
        if (d3d12) {
            copy.vertexFunc.d3d11Target = "vs_5_1";
            copy.fragmentFunc.d3d11Target = "ps_5_1";
            copy.computeFunc.d3d11Target = "cs_5_1";
        }
        std::vector<std::uint8_t> vs, fsb, csb;
        bool viaCache = true;
        struct Stage {
            gpu::ShaderFunction* fn;
            std::vector<std::uint8_t>* bytes;
            const char* name;
        };
        // the D3D11 device compiles compute itself: only D3D12 takes a compute stage from here.
        const Stage stages[] = {{&copy.vertexFunc, &vs, "vs"},
                                {&copy.fragmentFunc, &fsb, "fs"},
                                {d3d12 ? &copy.computeFunc : nullptr, &csb, "cs"}};
        bool overflowed = false;
        const StageCompiler compileStage = [&](const gpu::ShaderFunction& fn, std::vector<std::uint8_t>& out,
                                               std::string& error) {
            const bool ok = d3d_compile_stage(fn, out, error);
            if (!ok && error == kCompilerOverflow) overflowed = true;
            return ok;
        };
        for (const Stage& st : stages) {
            if (!st.fn || st.fn->bytecode.ptr || !st.fn->source)
                continue;  // given as bytecode already, or no such stage
            std::string error;
            const bool made = cached ? cached_stage_bytecode(fs::cache_dir() / "shaders", keyBase, st.name, *st.fn,
                                                             compileStage, *st.bytes, g_stats)
                                     : compileStage(*st.fn, *st.bytes, error);
            if (!made && overflowed) {
                // The backend would compile the same text on this thread and overflow it: it gets one that fails with a message.
                st.fn->source = "#error the HLSL compiler ran out of stack on this shader (make it simpler)\n";
                break;
            }
            if (!made) {
                viaCache = false;  // the backend compiles it and reports what is wrong
                break;
            }
            st.fn->bytecode = {st.bytes->data(), st.bytes->size()};
            st.fn->source = nullptr;
        }
        shader = make(viaCache ? &copy : nullptr);  // copy's bytes (vs, fsb) outlive this call
    } else if (backend == gpu::Backend::Vulkan) {
        gpu::ShaderDesc copy = desc;
        std::vector<std::uint8_t> bytes[3];
        shader = make(decode_spirv_stages(copy, bytes) ? &copy : nullptr);  // bytes outlive this call
    } else {
        shader = make(nullptr);
    }
#else
    (void)label;
    if (backend == gpu::Backend::Vulkan) {
        gpu::ShaderDesc copy = desc;
        std::vector<std::uint8_t> bytes[3];
        shader = make(decode_spirv_stages(copy, bytes) ? &copy : nullptr);  // bytes outlive this call
    } else if (backend == gpu::Backend::Metal && desc.fragmentFunc.source) {
        gpu::ShaderDesc copy = desc;
        std::string fragment;
        bool changed = metal_out_of_line(desc.fragmentFunc.source, "fa_vsm_lookup", fragment);
        // The page look-up of the point, spot and area lights: the same way in the lit programs, which call it from
        // fa_shadow_local. The fog's march reads it from vol_shadow_local and keeps it inline: with a call there Apple's
        // compiler made a program that wrote garbage into blocks of the fog, even with no such light in the scene.
        std::string lights;
        if (std::string_view(desc.fragmentFunc.source).find(" fa_shadow_local(") != std::string_view::npos &&
            metal_out_of_line(changed ? std::string_view(fragment) : std::string_view(desc.fragmentFunc.source),
                              "fa_vsm_light_lookup", lights)) {
            fragment = std::move(lights);
            changed = true;
        }
        // The light the ray traced effect solved, spread to the full-size pixels: twenty-five texels of two images, which
        // the cut-out programs of the mesh have no room for inline.
        std::string many;
        if (metal_out_of_line(changed ? std::string_view(fragment) : std::string_view(desc.fragmentFunc.source),
                              "fa_rt_many", many)) {
            fragment = std::move(many);
            changed = true;
        }
        // MeshRenderer.groundBlend: eight texels of an image and the page table, in every lit program.
        std::string ground;
        if (metal_out_of_line(changed ? std::string_view(fragment) : std::string_view(desc.fragmentFunc.source),
                              "fa_ground_blend", ground)) {
            fragment = std::move(ground);
            changed = true;
        }
        if (changed) copy.fragmentFunc.source = fragment.c_str();
        shader = make(changed ? &copy : nullptr);  // the backend compiles the text during this call
    } else {
        shader = make(nullptr);
    }
#endif
    ++g_stats.programs;
    g_stats.createMs += std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
    return shader;
}

gpu::Shader make_shader(gpu::Device& device, const gpu::ShaderDesc& desc, const char* label) {
    return make_shader_via(device.backend(), desc, label, [&](const gpu::ShaderDesc* prepared) {
        return device.make_shader(prepared ? *prepared : desc);
    });
}

const ShaderBuildStats& shader_build_stats() { return g_stats; }
void reset_shader_build_stats() { g_stats = ShaderBuildStats{}; }

const char* shader_cache_mode(gpu::Backend backend) {
    if (!engine_caches_here() || fs::cache_dir().empty()) return "none";
    if (backend == gpu::Backend::D3d12) return "d3d12-dxbc";
    return backend == gpu::Backend::D3d11 ? "d3d11-dxbc" : "none";
}

}  // namespace fa::render
