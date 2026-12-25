// A headset's images through the whole engine (docs/design/XR.md, "Images"), against the simulated OpenXR runtime
// (engine/platform/tests/programs/xr_fake), whose swapchain images are made by the renderer's own device. Most cases
// carry them in the Direct3D 11 structures whatever the backend draws them (a handle is a number or a pointer): Direct3D
// 11 on Windows (WARP), OpenGL on Linux, Metal on a Mac. The Vulkan cases need a Vulkan renderer (lavapipe).
#include <doctest.h>

#if defined(FA_XR_FAKE_MANIFEST)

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

std::uint64_t make_image(void* context, std::int64_t, std::uint32_t width, std::uint32_t height) {
    Owner& owner = *static_cast<Owner*>(context);
    gpu::ImageDesc desc;
    desc.usage.colorAttachment = true;
    desc.width = static_cast<int>(width);
    desc.height = static_cast<int>(height);
    desc.pixelFormat = gpu::PixelFormat::Srgb8A8;
    desc.sampleCount = 1;
    desc.label = "simulated headset image";
    Owner::Made made;
    made.image = owner.device->make_image(desc);
    made.width = desc.width;
    made.height = desc.height;
    // A Vulkan runtime hands its images over ready to be drawn into: cleared once, the image is in that layout.
    if (owner.device->backend() == gpu::Backend::Vulkan) {
        gpu::ViewDesc view;
        view.colorAttachment.image = made.image;
        const gpu::View target = owner.device->make_view(view);
        gpu::PassDesc pass;
        pass.label = "clear";
        pass.color = target;
        pass.format.color = desc.pixelFormat;
        pass.colorLoad = gpu::LoadAction::Clear;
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
bool shown(const fa_xr_fake::Control& runtime, const Owner& owner, int eye, Image& out) {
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

Counted count(const Image& image) {
    Counted out;
    for (std::size_t i = 0; i + 3 < image.rgba.size(); i += 4) {
        const int r = image.rgba[i], g = image.rgba[i + 1], b = image.rgba[i + 2];
        if (r - g > 40 && r - b > 40) ++out.red;
        if (r > 30 && r < 200 && std::abs(r - g) < 8 && std::abs(r - b) < 8) ++out.grey;
    }
    return out;
}

// Pixels of which some channel differs by more than 2: a second transfer curve moves a mid grey by tens.
int differing(const Image& a, const Image& b) {
    if (a.width != b.width || a.height != b.height) return -1;
    int out = 0;
    for (std::size_t i = 0; i + 3 < a.rgba.size(); i += 4)
        if (std::abs(int(a.rgba[i]) - int(b.rgba[i])) > 2 || std::abs(int(a.rgba[i + 1]) - int(b.rgba[i + 1])) > 2 ||
            std::abs(int(a.rgba[i + 2]) - int(b.rgba[i + 2])) > 2)
            ++out;
    return out;
}

void check_eyes(Engine& e, const fa_xr_fake::Control& runtime, const Owner& owner) {
    for (int eye = 0; eye < 2; ++eye) {
        CAPTURE(eye);
        Image headset, window, drawn;
        REQUIRE(shown(runtime, owner, eye, headset));
        std::string err;
        REQUIRE_MESSAGE(e.capture_scaled(window, 1.0, &err), err);
        REQUIRE_MESSAGE(e.renderer()->capture_eye(eye, drawn, &err), err);
        CHECK(headset.width == kEye);
        CHECK(headset.height == kEye);
        CHECK(count(headset).red > 50);
        CHECK(count(headset).grey > 50);
        CHECK(differing(headset, drawn) == 0);
    }
}

// The pose the layer was sent with, placed in the world by the origin, is where each eye was drawn from. `back` and
// `centre` are the recentre.
void check_drawn_pose(Engine& e, const fa_xr_fake::Control& runtime, const Mat4& origin, Quat back = {},
                      Vec3 centre = {}) {
    for (int eye = 0; eye < 2; ++eye) {
        CAPTURE(eye);
        float p[3] = {}, q[4] = {};
        REQUIRE(runtime.layerPose(eye, p, q));
        Vec3 position, forward;
        REQUIRE(RendererTestAccess::eye_camera(*e.renderer(), eye, position, forward));
        const Vec3 expected = origin.transform_point(back.rotate(Vec3{p[0], p[1], p[2]} - centre));
        const Vec3 ahead = normalize(origin.transform_dir((back * Quat{q[0], q[1], q[2], q[3]}).rotate({0, 0, -1})));
        CHECK(length(position - expected) < 1e-4f);
        CHECK(length(forward - ahead) < 1e-4f);
    }
}

// Where the last frame's layer puts the left eye.
Vec3 sent_position(const fa_xr_fake::Control& runtime) {
    float p[3] = {}, q[4] = {};
    REQUIRE(runtime.layerPose(0, p, q));
    return {p[0], p[1], p[2]};
}

// A head that walks and turns with every frame of the headset.
void walking_head(const fa_xr_fake::Control& runtime) {
    const float at[3] = {0.1f, 1.6f, 0.2f}, per[3] = {0.01f, 0.002f, -0.01f};
    runtime.head(at, 10.0f, per, 2.0f);
}

#define XR_GAME(engine, game, config)                                                                                  \
    Engine engine;                                                                                                     \
    do {                                                                                                               \
        std::string err;                                                                                               \
        REQUIRE_MESSAGE(engine.init(config, nullptr, &err), err);                                                      \
    } while (false)

}  // namespace

TEST_CASE("xr images: each eye reaches the headset's image with the bytes of the picture, and the session says so") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    const Json info = call(e, "xr.info");
    CHECK(info.value("state", "") == "focused");
    REQUIRE(info.contains("images"));
    CHECK(info.at("images").value("api", "") == "d3d11");
    CHECK(info.at("images").value("format", "") != "");
    CHECK(info.at("images").value("width", 0) == kEye);
    CHECK(info.at("images").value("height", 0) == kEye);
    CHECK(info.at("images").value("count", 0) == 3);
    CHECK(runtime.calls("xrGetD3D11GraphicsRequirementsKHR") > 0);
    CHECK(runtime.calls("xrCreateSwapchain") == 2);
    CHECK(runtime.calls("projectionLayer") > 0);
    check_eyes(e, runtime, owner);
    CHECK(std::string(runtime.violations()) == "");
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
}

// No CI machine has an OpenGL ES device, so this goes only as far as what the runtime is asked for.
TEST_CASE("xr images: OpenGL ES asks the runtime by its own names") {
    Game game("off");
    const fa_xr_fake::Control& runtime = simulated("XR_KHR_opengl_es_enable");
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::OpenGLES));
    if (!connect(e, runtime, owner)) return;
    const auto refused = e.commands().call("xr.start", Json::object());
    CHECK_FALSE(refused.ok);  // without an OpenGL ES context there is nothing to bind the session to
    CHECK(runtime.calls("xrGetOpenGLESGraphicsRequirementsKHR") > 0);
    CHECK(runtime.calls("xrGetOpenGLGraphicsRequirementsKHR") == 0);
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr images: a runtime without a format the renderer writes is an error with both lists") {
    Game game("off");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    const std::int64_t unorm[] = {10, 28};
    runtime.formats(unorm, 2);
    const auto refused = e.commands().call("xr.start", Json::object());
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("offers 10, 28") != std::string::npos);
    CHECK(refused.error.dump().find("writes 29") != std::string::npos);
    CHECK(runtime.liveHandles() == 0);
    const std::int64_t srgb[] = {29};
    runtime.formats(srgb, 1);
    call(e, "xr.start");
    frames(e, 8);
    CHECK(runtime.calls("projectionLayer") > 0);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: a swapchain call that fails at the start leaves no session and no handle") {
    Game game("off");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    const struct {
        const char* function;
        int skip;  // 1: the second eye's
    } cases[] = {{"xrEnumerateSwapchainFormats", 0},
                 {"xrCreateSwapchain", 0},
                 {"xrCreateSwapchain", 1},
                 {"xrEnumerateSwapchainImages", 0},
                 {"xrGetD3D11GraphicsRequirementsKHR", 0}};
    for (const auto& c : cases) {
        CAPTURE(c.function);
        CAPTURE(c.skip);
        runtime.fail(c.function, openxr::XR_ERROR_RUNTIME_FAILURE, c.skip, 1);
        const auto refused = e.commands().call("xr.start", Json::object());
        CHECK_FALSE(refused.ok);
        CHECK(refused.error.dump().find(c.function) != std::string::npos);
        CHECK(runtime.liveHandles() == 0);
        frames(e, 1);
    }
    call(e, "xr.start");
    frames(e, 8);
    CHECK(runtime.calls("projectionLayer") > 0);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: a frame whose images cannot be had is left out, and three in a row stop them") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    REQUIRE(runtime.calls("projectionLayer") > 0);
    const struct {
        const char* function;
        int skip;  // 1: the second eye's
    } cases[] = {{"xrAcquireSwapchainImage", 0},
                 {"xrAcquireSwapchainImage", 1},
                 {"xrWaitSwapchainImage", 1},
                 {"xrReleaseSwapchainImage", 0}};
    for (const auto& c : cases) {
        CAPTURE(c.function);
        CAPTURE(c.skip);
        runtime.fail(c.function, openxr::XR_ERROR_RUNTIME_FAILURE, c.skip, 1);
        frames(e, 2);
        const int before = runtime.calls("projectionLayer");
        frames(e, 3);
        CHECK(runtime.calls("projectionLayer") > before);
    }
    check_eyes(e, runtime, owner);
    CHECK(std::string(runtime.violations()) == "");

    runtime.fail("xrAcquireSwapchainImage", openxr::XR_ERROR_RUNTIME_FAILURE, 0, 1000);
    frames(e, 6);
    const int stopped = runtime.calls("projectionLayer");
    const int acquired = runtime.calls("xrAcquireSwapchainImage");
    frames(e, 4);
    CHECK(runtime.calls("projectionLayer") == stopped);
    CHECK(runtime.calls("xrAcquireSwapchainImage") == acquired);
    CHECK(call(e, "xr.info").value("state", "") == "focused");  // the headset still gets its frames

    runtime.fail("xrAcquireSwapchainImage", 0, 0, 0);
    call(e, "xr.stop");
    frames(e, 10);
    call(e, "xr.start");
    frames(e, 8);
    CHECK(runtime.calls("projectionLayer") > stopped);
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr images: a new render scale makes new swapchains and destroys the old ones") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    REQUIRE(runtime.calls("xrCreateSwapchain") == 2);
    e.set_render_scale(0.5);
    frames(e, 4);
    CHECK(runtime.calls("xrCreateSwapchain") == 4);
    CHECK(runtime.calls("xrDestroySwapchain") == 2);
    CHECK(call(e, "xr.info").at("images").value("width", 0) == kEye / 2);
    Image image;
    REQUIRE(shown(runtime, owner, 0, image));
    CHECK(image.width == kEye / 2);
    CHECK(count(image).red > 10);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: xr.renderScale of factoria.json sizes the eyes and their swapchains from the start") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"renderScale":0.5)");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    const Json info = call(e, "xr.info");
    REQUIRE(info.contains("images"));
    CHECK(info.at("images").value("width", 0) == kEye / 2);
    CHECK(info.at("images").value("height", 0) == kEye / 2);
    CHECK(runtime.calls("xrCreateSwapchain") == 2);  // none made at the recommended size first
    Image image;
    REQUIRE(shown(runtime, owner, 0, image));
    CHECK(image.width == kEye / 2);
    CHECK(image.height == kEye / 2);
    CHECK(count(image).red > 10);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: a headset that asks for no picture gets none, and its frames still end") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    runtime.act("state", openxr::XR_SESSION_STATE_SYNCHRONIZED);
    frames(e, 2);
    const int acquired = runtime.calls("xrAcquireSwapchainImage");
    const int layers = runtime.calls("projectionLayer");
    const int ended = runtime.calls("xrEndFrame");
    frames(e, 4);
    CHECK(runtime.calls("xrAcquireSwapchainImage") == acquired);
    CHECK(runtime.calls("projectionLayer") == layers);
    CHECK(runtime.calls("xrEndFrame") == ended + 4);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: a session lost with images goes on flat and can be started again") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    for (const char* loss : {"lossPending", "instanceLoss"}) {
        CAPTURE(loss);
        frames(e, 8);
        const int layers = runtime.calls("projectionLayer");
        REQUIRE(layers > 0);
        runtime.act(loss, 0);
        frames(e, 6);
        CHECK(call(e, "xr.info").value("state", "") == "off");
        CHECK_FALSE(e.renderer()->stereo());
        CHECK(runtime.liveHandles() == 0);
        call(e, "xr.start");
        frames(e, 8);
        CHECK(runtime.calls("projectionLayer") > layers);
    }
}

TEST_CASE("xr images: a headset on another GPU is an error that names both and how to solve it") {
    CHECK(render::xr_same_adapter(false, {1, 0}, {2, 0}, "a", "b").ok());  // a device without a LUID
    CHECK(render::xr_same_adapter(true, {2, 0}, {2, 0}, "a", "b").ok());
    const Result<void> other = render::xr_same_adapter(true, {1, 0}, {2, 0}, "Card A", "Card B");
    REQUIRE_FALSE(other.ok());
    CHECK(other.error().message.find("(Card B)") != std::string::npos);
    CHECK(other.error().message.find("(Card A)") != std::string::npos);
    CHECK(other.error().hint.find("\"start\": \"auto\"") != std::string::npos);

    Game game("off");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    const gpu::GpuIdentity& gpu = owner.device->info().gpu;
    if (!gpu.luidValid) {
        MESSAGE("this device has no LUID (not Direct3D): the start on another GPU is skipped");
        return;
    }
    runtime.adapter(gpu.luidLow + 1, gpu.luidHigh);
    const auto refused = e.commands().call("xr.start", Json::object());
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("another GPU") != std::string::npos);
    CHECK(runtime.liveHandles() == 0);
}

// ---- Vulkan -----------------------------------------------------------------------------------------------------

namespace {

// True when the engine draws with Vulkan; a MESSAGE otherwise.
bool vulkan_engine(Engine& e) {
    gpu::Device* device = e.renderer() ? RendererTestAccess::device(*e.renderer()) : nullptr;
    if (device && device->backend() == gpu::Backend::Vulkan) return true;
    const char* required = std::getenv("FA_VULKAN_REQUIRE");  // the Linux CI job, which has lavapipe
    if (gpu_backend_available(GpuBackend::Vulkan))
        REQUIRE_MESSAGE(!(required && std::string(required) == "1"), "FA_VULKAN_REQUIRE=1 but Vulkan did not start");
    MESSAGE("no Vulkan renderer here: the headset's Vulkan images are skipped");
    return false;
}

}  // namespace

TEST_CASE("xr images: Vulkan makes its instance and device through the runtime when the game starts with a headset") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated("XR_KHR_vulkan_enable2");
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::Vulkan, "vulkan"));
    if (!vulkan_engine(e) || !connect(e, runtime, owner)) return;
    CHECK(runtime.calls("xrCreateVulkanInstanceKHR") == 1);
    CHECK(runtime.calls("xrCreateVulkanDeviceKHR") == 1);
    frames(e, 8);
    CHECK(call(e, "xr.info").at("images").value("api", "") == "vulkan");
    CHECK(runtime.calls("projectionLayer") > 0);
    check_eyes(e, runtime, owner);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: Vulkan with a device already made takes XR_KHR_vulkan_enable, and says when there is none") {
    Game game("off");
    const fa_xr_fake::Control& runtime = simulated("XR_KHR_vulkan_enable2");
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::Vulkan, "vulkan"));
    if (!vulkan_engine(e) || !connect(e, runtime, owner)) return;
    const auto refused = e.commands().call("xr.start", Json::object());
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("XR_KHR_vulkan_enable2") != std::string::npos);
    CHECK(runtime.liveHandles() == 0);

    runtime.extension("XR_KHR_vulkan_enable", 1);
    runtime.vulkanExtensions("VK_FA_missing_instance", "");
    const auto lacking = e.commands().call("xr.start", Json::object());
    CHECK_FALSE(lacking.ok);
    CHECK(lacking.error.dump().find("VK_FA_missing_instance") != std::string::npos);

    runtime.vulkanExtensions("", "");
    // No GPU named (the simulated runtime knows none of a device it did not make): an error, not a session.
    const auto unnamed = e.commands().call("xr.start", Json::object());
    CHECK_FALSE(unnamed.ok);
    CHECK(unnamed.error.dump().find("names no GPU") != std::string::npos);
    runtime.vulkanPhysicalDevice(const_cast<void*>(owner.device->native().physicalDevice));  // the game's own
    call(e, "xr.start");
    frames(e, 8);
    CHECK(runtime.calls("xrGetVulkanGraphicsRequirementsKHR") > 0);
    CHECK(runtime.calls("xrCreateVulkanDeviceKHR") == 0);
    CHECK(runtime.calls("projectionLayer") > 0);
    check_eyes(e, runtime, owner);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: a Vulkan device that cannot be made for the headset is made without it") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated("XR_KHR_vulkan_enable2");
    runtime.fail("xrCreateVulkanInstanceKHR", -2, 0, 100);  // XR_ERROR_RUNTIME_FAILURE
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::Vulkan, "vulkan"));
    if (!vulkan_engine(e)) return;
    CHECK(runtime.calls("xrCreateVulkanInstanceKHR") == 1);  // the second start asks the runtime nothing
    frames(e, 4);
    CHECK(runtime.calls("xrCreateInstance") == 1);  // the game did not try the headset at its first frame
    CHECK(runtime.calls("xrCreateSession") == 0);
    CHECK(call(e, "xr.info").value("state", "") == "off");
}

TEST_CASE("xr images: a frame without a fixed step is drawn with the head pose it is sent with") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    walking_head(runtime);
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    for (int i = 0; i < 4; ++i) {  // a display at four times the fixed rate: three of these have no step
        CAPTURE(i);
        const Vec3 before = sent_position(runtime);
        e.frame(kDt / 4);
        CHECK(length(sent_position(runtime) - before) > 1e-3f);  // a new frame, not the last one again
        check_drawn_pose(e, runtime, Mat4::identity());
    }
}

TEST_CASE("xr images: a paused game is drawn with the head pose it is sent with") {
    Game game("auto");
    const fa_xr_fake::Control& runtime = simulated();
    walking_head(runtime);
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    e.set_paused(true);
    for (int i = 0; i < 4; ++i) {
        CAPTURE(i);
        const Vec3 before = sent_position(runtime);
        e.frame(kDt);
        CHECK(length(sent_position(runtime) - before) > 1e-3f);  // a new frame, not the last one again
        check_drawn_pose(e, runtime, Mat4::identity());
    }
    e.set_paused(false);
    frames(e, 2);
    check_drawn_pose(e, runtime, Mat4::identity());
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr images: a recentred head under a turned and scaled origin is drawn with the pose it is sent with") {
    Game game("auto", R"("Transform":{"position":[3,0.5,-1],"rotation":[0,90,0],"scale":[2,2,2]},"XROrigin":{})");
    const fa_xr_fake::Control& runtime = simulated();
    const float still[3] = {0, 0, 0}, first[3] = {0.3f, 1.6f, -0.2f}, then[3] = {0.6f, 1.7f, -0.5f};
    runtime.head(first, 30.0f, still, 0);
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    call(e, "xr.recenter");
    frames(e, 2);
    runtime.head(then, 50.0f, still, 0);
    e.frame(kDt / 4);
    const Mat4 origin =
        Mat4::translate({3, 0.5f, -1}) * Mat4::from_quat(Quat::from_euler_deg({0, 90, 0})) * Mat4::scale({2, 2, 2});
    check_drawn_pose(e, runtime, origin, Quat::from_euler_deg({0, -30, 0}), {0.3f, 0, -0.2f});
}

TEST_CASE("xr images: a seated game is drawn with the head pose it is sent with") {
    Game game("auto", R"("Transform":{},"XROrigin":{"space":"local"})");
    const fa_xr_fake::Control& runtime = simulated();
    walking_head(runtime);
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    e.frame(kDt / 4);
    check_drawn_pose(e, runtime, Mat4::identity());
}

TEST_CASE("xr images: a replay asks no headset for anything, not even before its graphics start") {
    Game game("required");
    const fa_xr_fake::Control& runtime = simulated();
    game.put("replay.json", R"({"frames":{"2":{"press":["jump"]}}})");
    HeadlessRunOptions options;
    options.frames = 4;
    options.inputReplayPath = (game.dir / "replay.json").generic_string();
    Json report;
    CHECK_MESSAGE(run_headless(game.config(render::XrApi::D3d11), options, &report) == 0, report.dump());
    CHECK(runtime.calls("xrNegotiateLoaderRuntimeInterface") == 0);
    CHECK(runtime.calls("xrCreateInstance") == 0);
}

TEST_CASE("xr images: a game that needs a headset ends when the headset's images cannot be made") {
    Game game("required");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    runtime.fail("xrCreateSwapchain", -2, 0, 100);  // XR_ERROR_RUNTIME_FAILURE
    frames(e, 1);
    CHECK(e.quit_requested());
    CHECK(e.runtime_impl().xrRequiredFailure.find("needs a headset") != std::string::npos);
    CHECK(e.runtime_impl().xrRequiredFailure.find("xrCreateSwapchain") != std::string::npos);
    CHECK(runtime.liveHandles() == 0);
}

#endif
