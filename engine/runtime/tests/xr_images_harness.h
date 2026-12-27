// What the tests of a headset's images and layers share (xr_images_tests.cpp, xr_layers_tests.cpp): the simulated
// runtime, swapchain images made by the renderer's own device, and a small game.
#pragma once

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/platform/openxr.h"
#include "fa/platform/xr.h"
#include "fa/render/renderer.h"
#include "fa/render/xr_graphics.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/gpu_backend_choice.h"
#include "fa/runtime/internal/engine_impl.h"
#include "gpu/device.h"
#include "programs/xr_fake/fake_client.h"
#include "renderer_test_access.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr double kDt = 1.0 / 60.0;
constexpr int kEye = 160;

// What the simulated runtime's swapchains are made of. The images live as long as the renderer's device.
struct Owner {
    gpu::Device* device = nullptr;
    struct Made {
        gpu::Image image;
        std::uint64_t handle = 0;
        int width = 0, height = 0;
    };
    std::vector<Made> images;
};

std::uint64_t make_image(void* context, std::int64_t format, std::uint32_t width, std::uint32_t height) {
    Owner& owner = *static_cast<Owner*>(context);
    // DXGI_FORMAT_D32_FLOAT, VK_FORMAT_D32_SFLOAT, GL_DEPTH_COMPONENT32F.
    const bool depth = format == 40 || format == 126 || format == 0x8CAC;
    gpu::ImageDesc desc;
    desc.usage.colorAttachment = !depth;
    desc.usage.depthStencilAttachment = depth;
    desc.width = static_cast<int>(width);
    desc.height = static_cast<int>(height);
    desc.pixelFormat = depth ? gpu::PixelFormat::Depth : gpu::PixelFormat::Srgb8A8;
    desc.sampleCount = 1;
    desc.label = "simulated headset image";
    Owner::Made made;
    made.image = owner.device->make_image(desc);
    made.width = desc.width;
    made.height = desc.height;
    // A Vulkan runtime hands its images over ready to be drawn into: cleared once, the image is in that layout.
    if (owner.device->backend() == gpu::Backend::Vulkan) {
        gpu::ViewDesc view;
        if (depth)
            view.depthStencilAttachment.image = made.image;
        else
            view.colorAttachment.image = made.image;
        const gpu::View target = owner.device->make_view(view);
        gpu::PassDesc pass;
        pass.label = "clear";
        if (depth) {
            pass.depth = target;
            pass.format.color = gpu::PixelFormat::None;
            pass.format.depth = desc.pixelFormat;
            pass.depthLoad = gpu::LoadAction::Clear;
            pass.depthStore = gpu::StoreAction::Store;
        } else {
            pass.color = target;
            pass.format.color = desc.pixelFormat;
            pass.colorLoad = gpu::LoadAction::Clear;
        }
        gpu::CommandList& list = owner.device->begin_commands("simulated headset image");
        list.begin_pass(pass);
        list.end_pass();
        owner.device->submit(list);
        owner.device->commit();
        owner.device->destroy_view(target);
    }
    const gpu::NativeImage native = owner.device->native_image(made.image);
    if (native.glTexture != 0)
        made.handle = native.glTexture;
    else if (native.vkImage != 0)
        made.handle = native.vkImage;
    else
        made.handle = static_cast<std::uint64_t>(
            reinterpret_cast<std::uintptr_t>(native.resource ? native.resource : native.texture));
    owner.images.push_back(made);
    return made.handle;
}

// A head under the origin and two cards in front of it: a red one and a grey one.
struct Game {
    stdfs::path dir = fs::make_temp_dir("fa_xr_images_test").value();

    // `xr`: more members of factoria.json "xr", each with its leading comma.
    explicit Game(const char* start, const char* origin = R"("Transform":{},"XROrigin":{})", const char* xr = "") {
        put("factoria.json", std::string(R"({"format":"factoria.project/1","name":"Images","id":"com.example.images",
              "mainScene":"main.scene.json","display":{"width":200,"height":200},"xr":{"start":")") +
                                 start + "\"" + xr + "}}");
        put("main.scene.json", std::string(R"({"format":"factoria.scene/1","entities":[
            {"id":"player","components":{)") +
                                   origin + R"(},"children":[
              {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"}}}]},
            {"id":"red","components":{"Transform":{"position":[-0.4,1.6,-2],"scale":[0.5,0.5,0.01]},
              "MeshRenderer":{"mesh":"cube","color":"#ff2010"}}},
            {"id":"grey","components":{"Transform":{"position":[0.4,1.6,-2],"scale":[0.5,0.5,0.01]},
              "MeshRenderer":{"mesh":"cube","color":"#808080"}}}]})");
    }
    ~Game() {
        xr::set_default_runtime_manifest({});
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(render::XrApi api, const char* backend = "") const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        c.xrWithoutWindow = true;
        c.xrImagesApi = api;
        c.gpuBackend = backend;
        return c;
    }
};

// The simulated runtime with one graphics extension, and eyes small enough to draw in software.
const fa_xr_fake::Control& simulated(const char* extension = "XR_KHR_D3D11_enable") {
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
    runtime.extension(extension, 1);
    runtime.set("eyeWidth", kEye);
    runtime.set("eyeHeight", kEye);
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
    return runtime;
}

// Hands the runtime the engine's device, before the first frame; false (with a MESSAGE) without a GPU.
bool connect(Engine& e, const fa_xr_fake::Control& runtime, Owner& owner) {
    owner.device = e.renderer() ? RendererTestAccess::device(*e.renderer()) : nullptr;
    if (!owner.device) {
        MESSAGE("no GPU here: the headset's images are skipped");
        return false;
    }
    runtime.images(make_image, &owner);
    // OpenGL has a context and no device: the simulated runtime takes the empty pointer from these games.
    if (owner.device->backend() == gpu::Backend::Gl || owner.device->backend() == gpu::Backend::Gles3)
        runtime.set("bareDevice", 1);
    const gpu::GpuIdentity& gpu = owner.device->info().gpu;
    if (gpu.luidValid) runtime.adapter(gpu.luidLow, gpu.luidHigh);
    return true;
}

void frames(Engine& e, int count) {
    for (int i = 0; i < count; ++i) e.frame(kDt);
}

Json call(Engine& e, const char* command) {
    auto r = e.commands().call(command, Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

// The image the runtime shows for one eye.
[[maybe_unused]] bool shown(const fa_xr_fake::Control& runtime, const Owner& owner, int eye, Image& out) {
    const std::uint64_t handle = runtime.shown(eye);
    for (const Owner::Made& made : owner.images) {
        if (made.handle != handle) continue;
        std::vector<std::uint8_t> pixels;
        const Result<void> read = owner.device->read_image_rgba8(made.image, made.width, made.height, pixels);
        REQUIRE_MESSAGE(read.ok(), (read.ok() ? std::string() : read.error().to_string()));
        out.width = made.width;
        out.height = made.height;
        out.rgba = std::move(pixels);
        return true;
    }
    return false;
}

struct Counted {
    int red = 0, grey = 0;
};

[[maybe_unused]] Counted count(const Image& image) {
    Counted out;
    for (std::size_t i = 0; i + 3 < image.rgba.size(); i += 4) {
        const int r = image.rgba[i], g = image.rgba[i + 1], b = image.rgba[i + 2];
        if (r - g > 40 && r - b > 40) ++out.red;
        if (r > 30 && r < 200 && std::abs(r - g) < 8 && std::abs(r - b) < 8) ++out.grey;
    }
    return out;
}

// Pixels of which some channel differs by more than 4: a second transfer curve moves a mid grey by tens, while a software
// rasterizer rounds the sRGB conversions its own way. The largest difference is said when there is any.
[[maybe_unused]] int differing(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height) return -1;
    int out = 0, worst = 0;
    for (std::size_t i = 0; i + 3 < a.rgba.size(); i += 4) {
        int here = 0;
        for (std::size_t c = 0; c < 3; ++c) here = std::max(here, std::abs(int(a.rgba[i + c]) - int(b.rgba[i + c])));
        worst = std::max(worst, here);
        if (here > 4) ++out;
    }
    if (out != 0) MESSAGE("the largest difference of a channel is ", worst);
    return out;
}

// True when the engine draws with Vulkan; a MESSAGE otherwise.
[[maybe_unused]] bool vulkan_engine(Engine& e) {
    gpu::Device* device = e.renderer() ? RendererTestAccess::device(*e.renderer()) : nullptr;
    if (device && device->backend() == gpu::Backend::Vulkan) return true;
    const char* required = std::getenv("FA_VULKAN_REQUIRE");  // the Linux CI job, which has lavapipe
    if (gpu_backend_available(GpuBackend::Vulkan))
        REQUIRE_MESSAGE(!(required && std::string(required) == "1"), "FA_VULKAN_REQUIRE=1 but Vulkan did not start");
    MESSAGE("no Vulkan renderer here: the headset's Vulkan images are skipped");
    return false;
}

}  // namespace

#define XR_GAME(engine, game, config)                                                                                  \
    Engine engine;                                                                                                     \
    do {                                                                                                               \
        std::string err;                                                                                               \
        REQUIRE_MESSAGE(engine.init(config, nullptr, &err), err);                                                      \
    } while (false)
