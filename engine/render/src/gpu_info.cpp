// The GPU the renderer is on (fa/render/gpu_info.h): the adapter's name, vendor and memory from the graphics API.
#include "fa/render/gpu_info.h"

#include <algorithm>
#include <cctype>
#include <cstring>
#include <string>
#include <string_view>

#include "gpu/sokol_native.h"
#include "render_internal.h"

#if defined(SOKOL_D3D11)
#define WIN32_LEAN_AND_MEAN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <d3d11.h>
#include <dxgi.h>
#elif defined(SOKOL_GLCORE) || defined(SOKOL_GLES3)
#if defined(SOKOL_GLES3)
#include <GLES3/gl3.h>
#else
#define GL_GLEXT_PROTOTYPES 1
#include <GL/gl.h>
#include <GL/glext.h>
#endif
#endif

#if defined(SOKOL_METAL)
namespace fa::render {
bool gpu_info_metal(const void* mtlDevice, GpuInfo& info);  // gpu_info_metal.mm
}
#endif

namespace fa::render {

namespace {

std::string lower(std::string_view s) {
    std::string out(s);
    std::transform(out.begin(), out.end(), out.begin(), [](unsigned char c) { return char(std::tolower(c)); });
    return out;
}
bool has(const std::string& hay, const char* needle) { return hay.find(needle) != std::string::npos; }

// `needle` as a whole word: not inside another ("arm" is in "Karma", "ati" in "Mediatek Imagination"; "ARM" and "ATI" are vendors).
bool has_word(const std::string& hay, const char* needle) {
    const std::size_t len = std::strlen(needle);
    for (std::size_t at = hay.find(needle); at != std::string::npos; at = hay.find(needle, at + 1)) {
        const bool before = at == 0 || !std::isalnum(static_cast<unsigned char>(hay[at - 1]));
        const bool after = at + len >= hay.size() || !std::isalnum(static_cast<unsigned char>(hay[at + len]));
        if (before && after) return true;
    }
    return false;
}

}  // namespace

void classify_gpu(GpuInfo& info, std::string_view vendorString) {
    const std::string n = lower(info.name), v = lower(vendorString);
    const std::string all = n + " | " + v;
    info.software = has(all, "llvmpipe") || has(all, "softpipe") || has(all, "swrast") || has(all, "swiftshader") ||
                    has(all, "software rasterizer") || has(all, "microsoft basic render") || has(all, "warp");
    if (info.software) {
        info.vendor = has(all, "microsoft") ? "microsoft" : "mesa";
        if (has(all, "swiftshader")) info.vendor = "other";
        return;
    }
    if (has(all, "nvidia") || has(all, "geforce") || has(all, "quadro") || has_word(all, "rtx") ||
        has_word(all, "tegra"))
        info.vendor = "nvidia";
    else if (has(all, "apple"))
        info.vendor = "apple";
    else if (has(all, "amd") || has(all, "radeon") || has_word(all, "ati") || has(all, "advanced micro"))
        info.vendor = "amd";
    else if (has(all, "intel"))
        info.vendor = "intel";
    else if (has(all, "adreno") || has(all, "qualcomm"))
        info.vendor = "qualcomm";
    else if (has(all, "mali") || has_word(all, "arm"))
        info.vendor = "arm";
    else if (has(all, "microsoft"))
        info.vendor = "microsoft";
    else if (has(all, "mesa"))
        info.vendor = "mesa";
    else
        info.vendor = info.name.empty() && vendorString.empty() ? "" : "other";
}

Json GpuInfo::to_json() const {
    Json j = Json::object();
    j["backend"] = backend;
    j["name"] = name;
    j["vendor"] = vendor;
    j["driver"] = driver;
    j["memoryMB"] = memoryMB;
    j["unifiedMemory"] = unifiedMemory;
    j["software"] = software;
    return j;
}

#if defined(SOKOL_D3D11)
namespace {
std::string wide_to_utf8(const wchar_t* w) {
    const int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr);
    if (n <= 1) return {};
    std::string s(std::size_t(n), '\0');
    WideCharToMultiByte(CP_UTF8, 0, w, -1, s.data(), n, nullptr, nullptr);
    s.resize(std::size_t(n - 1));
    return s;
}
}  // namespace
#endif

GpuInfo query_gpu_info(gpu::Device& device) {
    GpuInfo info;
    info.backend.clear();  // Renderer::gpu_info() names it
    const gpu::Backend backend = device.backend();
#if defined(SOKOL_D3D11)
    if (backend != gpu::Backend::D3d11) return info;
    if (ID3D11Device* dev = static_cast<ID3D11Device*>(const_cast<void*>(device.native().device))) {
        IDXGIDevice* dxgiDevice = nullptr;
        if (SUCCEEDED(dev->QueryInterface(__uuidof(IDXGIDevice), reinterpret_cast<void**>(&dxgiDevice))) &&
            dxgiDevice) {
            IDXGIAdapter* adapter = nullptr;
            if (SUCCEEDED(dxgiDevice->GetAdapter(&adapter)) && adapter) {
                DXGI_ADAPTER_DESC desc{};
                if (SUCCEEDED(adapter->GetDesc(&desc))) {
                    info.name = wide_to_utf8(desc.Description);
                    // Integrated GPUs report little dedicated memory and a lot of shared system memory.
                    const std::uint64_t dedicated = std::uint64_t(desc.DedicatedVideoMemory);
                    info.memoryMB = std::int64_t(std::min<std::uint64_t>(dedicated / (1024 * 1024), 1u << 30));
                    if (info.memoryMB < 512) {
                        const std::uint64_t shared = std::uint64_t(desc.SharedSystemMemory);
                        info.memoryMB = std::int64_t(std::min<std::uint64_t>(shared / (1024 * 1024) / 2, 1u << 30));
                        info.unifiedMemory = true;
                    }
                }
                adapter->Release();
            }
            dxgiDevice->Release();
        }
    }
    classify_gpu(info);
#elif defined(SOKOL_GLCORE) || defined(SOKOL_GLES3)
    if (backend != gpu::Backend::Gl && backend != gpu::Backend::Gles3 && backend != gpu::Backend::WebGl2) return info;
    const auto str = [](GLenum e) {
        const GLubyte* s = glGetString(e);
        return s ? std::string(reinterpret_cast<const char*>(s)) : std::string();
    };
    info.name = str(GL_RENDERER);
    info.driver = str(GL_VERSION);
    const std::string vendorString = str(GL_VENDOR);
#if defined(SOKOL_GLCORE)
    // Video memory: the two vendor extensions that report it. GL_GPU_MEMORY_INFO_DEDICATED_VIDMEM_NVX is in KB, GL_TEXTURE_FREE_MEMORY_ATI
    // (its first number) is the free texture memory in KB, the best an AMD driver on GL says.
    GLint count = 0;
    glGetIntegerv(GL_NUM_EXTENSIONS, &count);
    bool nvx = false, ati = false;
    for (GLint i = 0; i < count && i < 4096; ++i) {
        const GLubyte* e = glGetStringi(GL_EXTENSIONS, GLuint(i));
        if (!e) continue;
        const char* s = reinterpret_cast<const char*>(e);
        nvx = nvx || std::strcmp(s, "GL_NVX_gpu_memory_info") == 0;
        ati = ati || std::strcmp(s, "GL_ATI_meminfo") == 0;
    }
    GLint kb = 0;
    if (nvx) {
        glGetIntegerv(0x9047 /* GL_GPU_MEMORY_INFO_DEDICATED_VIDMEM_NVX */, &kb);
        info.memoryMB = kb / 1024;
    } else if (ati) {
        GLint v[4] = {0, 0, 0, 0};
        glGetIntegerv(0x87FC /* GL_TEXTURE_FREE_MEMORY_ATI */, v);
        info.memoryMB = v[0] / 1024;
    }
    for (int i = 0; i < 16 && glGetError() != GL_NO_ERROR; ++i) {
    }  // an extension query must leave no error for the frame that follows (a lost context repeats one for ever: 16 at most)
#endif
    classify_gpu(info, vendorString);
    device.reset_state_cache();
#elif defined(SOKOL_METAL)
    if (backend == gpu::Backend::Metal && gpu_info_metal(device.native().device, info)) classify_gpu(info);
#else
    (void)backend;
#endif
    return info;
}

}  // namespace fa::render

// ---------------------------------------------------------------------------------------------------------------------
// The identity of the sokol context's GPU (gpu/sokol_native.h; DeviceInfo::gpu of a SokolDevice)
// ---------------------------------------------------------------------------------------------------------------------

namespace fa::gpu {

#if defined(SOKOL_GLCORE) || defined(SOKOL_GLES3) || defined(SOKOL_METAL)
namespace {
// The PCI vendor id of a classify_gpu vendor name (0: none of the five vendors the engine names).
std::uint32_t pci_vendor_of(const std::string& vendor) {
    if (vendor == "nvidia") return kPciVendorNvidia;
    if (vendor == "amd") return kPciVendorAmd;
    if (vendor == "intel") return kPciVendorIntel;
    if (vendor == "apple") return kPciVendorApple;
    if (vendor == "microsoft") return kPciVendorMicrosoft;
    return 0;
}

// GL and Metal name the GPU, not its PCI ids: the vendor from the name, deviceId 0.
GpuIdentity identity_from_names(render::GpuInfo& info, std::string_view vendorString) {
    render::classify_gpu(info, vendorString);
    GpuIdentity id;
    id.vendorId = pci_vendor_of(info.vendor);
    id.vendor = id.vendorId           ? gpu_vendor_from_pci(id.vendorId)
                : info.vendor.empty() ? GpuVendor::Unknown
                                      : GpuVendor::Other;
    id.software = info.software;
    return id;
}
}  // namespace
#endif

GpuIdentity native_gpu_identity(Backend backend, const NativeDevice& native, const void** adapter) {
    if (adapter) *adapter = nullptr;
    GpuIdentity id;
#if defined(SOKOL_D3D11)
    if (backend != Backend::D3d11) return id;
    if (ID3D11Device* dev = static_cast<ID3D11Device*>(const_cast<void*>(native.device))) {
        IDXGIDevice* dxgiDevice = nullptr;
        if (SUCCEEDED(dev->QueryInterface(__uuidof(IDXGIDevice), reinterpret_cast<void**>(&dxgiDevice))) &&
            dxgiDevice) {
            IDXGIAdapter* found = nullptr;
            if (SUCCEEDED(dxgiDevice->GetAdapter(&found)) && found) {
                DXGI_ADAPTER_DESC desc{};
                if (SUCCEEDED(found->GetDesc(&desc))) {
                    id.vendorId = desc.VendorId;
                    id.deviceId = desc.DeviceId;
                    id.luidValid = true;
                    id.luidLow = desc.AdapterLuid.LowPart;
                    id.luidHigh = desc.AdapterLuid.HighPart;
                    // WARP, the Microsoft Basic Render Driver: vendor 0x1414, device 0x8C.
                    id.software = desc.VendorId == kPciVendorMicrosoft && desc.DeviceId == 0x8C;
                }
                // The caller keeps the reference GetAdapter gave (native_release_adapter() drops it): the pointer stays
                // valid for as long as the device that handed it out.
                if (adapter)
                    *adapter = found;
                else
                    found->Release();
            }
            dxgiDevice->Release();
        }
    }
    id.vendor = gpu_vendor_from_pci(id.vendorId);
#elif defined(SOKOL_GLCORE) || defined(SOKOL_GLES3)
    (void)native;
    if (backend != Backend::Gl && backend != Backend::Gles3 && backend != Backend::WebGl2) return id;
    const auto str = [](GLenum e) {
        const GLubyte* s = glGetString(e);
        return s ? std::string(reinterpret_cast<const char*>(s)) : std::string();
    };
    render::GpuInfo info;
    info.name = str(GL_RENDERER);
    id = identity_from_names(info, str(GL_VENDOR));
#elif defined(SOKOL_METAL)
    if (backend != Backend::Metal) return id;
    render::GpuInfo info;
    if (render::gpu_info_metal(native.device, info)) id = identity_from_names(info, {});
#else
    (void)backend;
    (void)native;
#endif
    return id;
}

int native_gl_fragment_storage_blocks() {
#if defined(SOKOL_GLCORE)
    GLint n = 0;
    glGetIntegerv(0x90DA /* GL_MAX_FRAGMENT_SHADER_STORAGE_BLOCKS */, &n);
    for (int i = 0; i < 16 && glGetError() != GL_NO_ERROR; ++i) {
    }  // a driver without storage buffers does not know the name: it leaves 0 and no error for the frame
    return n;
#else
    return -1;
#endif
}

std::uint64_t native_gl_storage_block_size() {
#if defined(SOKOL_GLCORE) || (defined(SOKOL_GLES3) && !defined(__EMSCRIPTEN__))
    GLint64 n = 0;
    glGetInteger64v(0x90DE /* GL_MAX_SHADER_STORAGE_BLOCK_SIZE */, &n);
    for (int i = 0; i < 16 && glGetError() != GL_NO_ERROR; ++i) {
    }  // as native_gl_fragment_storage_blocks
    return n > 0 ? std::uint64_t(n) : 0;
#else
    return 0;
#endif
}

void native_release_adapter(const void* adapter) {
#if defined(SOKOL_D3D11)
    if (adapter) static_cast<IDXGIAdapter*>(const_cast<void*>(adapter))->Release();
#else
    (void)adapter;
#endif
}

}  // namespace fa::gpu
