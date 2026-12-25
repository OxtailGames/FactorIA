// Device::import_image: an image something else made (a headset runtime's swapchain image), drawn into and left to its
// owner. The bookkeeping on the recording device; a real round trip on the sokol backend of the build, on Direct3D 12's
// software device (WARP) and on a Vulkan device (lavapipe in CI), each where the machine has it.
#include "test_util.h"

#include <array>
#include <cstdint>
#include <cstdlib>
#include <memory>
#include <string>
#include <vector>

#include "gpu/d3d12_device.h"
#include "gpu/device.h"
#include "gpu/sokol_shaders.h"
#include "gpu/vulkan_device.h"

#define FA_SHADERS_SPIRV  // the Vulkan case draws with the header's own SPIR-V
#include "shaders/passthrough.glsl.h"

using namespace fa;

namespace {

gpu::ImageImport import_of(std::uint64_t handle, int width, int height, gpu::PixelFormat format) {
    gpu::ImageImport in;
    in.handle = handle;
    in.width = width;
    in.height = height;
    in.format = format;
    return in;
}

// The native handle of an image, as a runtime would hand it over.
std::uint64_t handle_of(const gpu::Device& device, gpu::Image image) {
    const gpu::NativeImage n = device.native_image(image);
    if (n.glTexture != 0) return n.glTexture;
    if (n.vkImage != 0) return n.vkImage;
    return static_cast<std::uint64_t>(reinterpret_cast<std::uintptr_t>(n.resource ? n.resource : n.texture));
}

// Makes an image as its owner would, imports it, clears it through the import and reads the owner's image.
void round_trip(gpu::Device& device) {
    gpu::ImageDesc desc;
    desc.usage.colorAttachment = true;
    desc.width = 8;
    desc.height = 4;
    desc.pixelFormat = gpu::PixelFormat::Rgba8;
    desc.sampleCount = 1;
    desc.label = "the owner's image";
    const gpu::Image owner = device.make_image(desc);
    REQUIRE(device.state(owner) == gpu::ResourceState::Valid);
    const auto clear = [&device](gpu::Image image, std::array<float, 4> colour) {
        gpu::ViewDesc view;
        view.colorAttachment.image = image;
        const gpu::View target = device.make_view(view);
        REQUIRE(device.state(target) == gpu::ResourceState::Valid);
        gpu::PassDesc pass;
        pass.label = "clear";
        pass.color = target;
        pass.format.color = gpu::PixelFormat::Rgba8;
        pass.colorLoad = gpu::LoadAction::Clear;
        pass.clearColor = {colour[0], colour[1], colour[2], colour[3]};
        gpu::CommandList& list = device.begin_commands("import");
        list.begin_pass(pass);
        list.end_pass();
        device.submit(list);
        device.commit();
        device.destroy_view(target);
    };
    // The owner hands its image over as a runtime does: drawn into already, so it is a render target.
    clear(owner, {0.0f, 0.0f, 0.0f, 1.0f});
    const gpu::Image imported = device.import_image(import_of(handle_of(device, owner), 8, 4, gpu::PixelFormat::Rgba8));
    REQUIRE(imported.valid());
    clear(imported, {0.2f, 0.4f, 0.6f, 1.0f});
    device.destroy_image(imported);  // forgets it: the owner's image is still there, with what was drawn

    std::vector<std::uint8_t> pixels;
    REQUIRE(device.read_image_rgba8(owner, 8, 4, pixels).ok());
    REQUIRE(pixels.size() == 8 * 4 * 4);
    CHECK(int(pixels[0]) == doctest::Approx(51).epsilon(0.03));
    CHECK(int(pixels[1]) == doctest::Approx(102).epsilon(0.03));
    CHECK(int(pixels[2]) == doctest::Approx(153).epsilon(0.03));
    device.destroy_image(owner);
}

// What a headset's runtime hands over for the depth of the surroundings: a 16 or 32 bit depth array, a layer per eye,
// here cleared to the window depth of 0.25 m, then of 0.5 m, of a projection with no far plane from 0.1 m. The see
// through unpack shader reads each layer back in metres (into an RGBA8 target: under 1 m).
void unpack_depth(gpu::Device& device) {
    gpu::ImageDesc desc;
    desc.usage.depthStencilAttachment = true;
    desc.type = gpu::ImageType::Array;
    desc.numSlices = 2;
    desc.width = 4;
    desc.height = 4;
    desc.pixelFormat = gpu::PixelFormat::Depth;
    desc.sampleCount = 1;
    desc.label = "the runtime's depth";
    const gpu::Image owner = device.make_image(desc);
    REQUIRE(device.state(owner) == gpu::ResourceState::Valid);

    gpu::ImageDesc into;
    into.usage.colorAttachment = true;
    into.width = 4;
    into.height = 4;
    into.pixelFormat = gpu::PixelFormat::Rgba8;
    into.sampleCount = 1;
    into.label = "metres";
    const gpu::Image target = device.make_image(into);
    gpu::ViewDesc colour;
    colour.colorAttachment.image = target;
    const gpu::View targetView = device.make_view(colour);

    const float window[2] = {1.0f - 0.1f / 0.25f, 1.0f - 0.1f / 0.5f};
    for (int layer = 0; layer < 2; ++layer) {
        gpu::ViewDesc attach;
        attach.depthStencilAttachment.image = owner;
        attach.depthStencilAttachment.slice = layer;
        const gpu::View view = device.make_view(attach);
        REQUIRE(device.state(view) == gpu::ResourceState::Valid);
        gpu::PassDesc pass;
        pass.label = "measure";
        pass.depth = view;
        pass.format.color = gpu::PixelFormat::None;
        pass.format.depth = gpu::PixelFormat::Depth;
        pass.format.samples = 1;
        pass.depthLoad = gpu::LoadAction::Clear;
        pass.depthStore = gpu::StoreAction::Store;
        pass.clearDepth = window[layer];
        gpu::CommandList& list = device.begin_commands("measure");
        list.begin_pass(pass);
        list.end_pass();
        device.submit(list);
        device.commit();
        device.destroy_view(view);
    }

    gpu::ImageImport import = import_of(handle_of(device, owner), 4, 4, gpu::PixelFormat::Depth);
    import.layers = 2;
    const gpu::Image imported = device.import_image(import);
    REQUIRE(imported.valid());
    gpu::ViewDesc sample;
    sample.texture.image = imported;
    const gpu::View texture = device.make_view(sample);
    REQUIRE(device.state(texture) == gpu::ResourceState::Valid);

    const float corners[6] = {-1.0f, -1.0f, 3.0f, -1.0f, -1.0f, 3.0f};
    gpu::BufferDesc vertices;
    vertices.size = sizeof(corners);
    vertices.data = gpu::Range{corners, sizeof(corners)};
    vertices.label = "full screen";
    const gpu::Buffer triangle = device.make_buffer(vertices);
    gpu::SamplerDesc nearest;
    nearest.minFilter = nearest.magFilter = gpu::Filter::Nearest;
    const gpu::Sampler sampler = device.make_sampler(nearest);
    const gpu::Shader shader = device.make_shader(gpu::generated_shader_desc(device, pt_unpack_shader_desc));
    gpu::PipelineDesc pd;
    pd.shader = shader;
    pd.depth.pixelFormat = gpu::PixelFormat::None;
    pd.colors[0].pixelFormat = gpu::PixelFormat::Rgba8;
    pd.sampleCount = 1;
    pd.layout.attrs[0].format = gpu::VertexFormat::Float2;
    const gpu::Pipeline pipeline = device.make_pipeline(pd);
    REQUIRE(device.state(pipeline) == gpu::ResourceState::Valid);

    for (int layer = 0; layer < 2; ++layer) {
        gpu::PassDesc pass;
        pass.label = "unpack";
        pass.color = targetView;
        pass.format.color = gpu::PixelFormat::Rgba8;
        pass.format.depth = gpu::PixelFormat::None;
        pass.colorLoad = gpu::LoadAction::Clear;
        gpu::CommandList& list = device.begin_commands("unpack");
        list.begin_pass(pass);
        list.set_pipeline(pipeline);
        gpu::Bindings bindings;
        bindings.vertexBuffers[0] = triangle;
        bindings.views[VIEW_pt_tex_native] = texture;
        bindings.samplers[SMP_pt_smp_native] = sampler;
        list.set_bindings(bindings);
        const pt_full_vs_params_t vu{};
        list.set_uniforms(UB_pt_full_vs_params, gpu::Range{&vu, sizeof(vu)});
        pt_unpack_params_t fu{};
        fu.unpack[0] = 0.1f;
        fu.unpack[2] = static_cast<float>(layer);
        list.set_uniforms(UB_pt_unpack_params, gpu::Range{&fu, sizeof(fu)});
        list.draw(0, 3, 1);
        list.end_pass();
        device.submit(list);
        device.commit();

        std::vector<std::uint8_t> pixels;
        REQUIRE(device.read_image_rgba8(target, 4, 4, pixels).ok());
        REQUIRE(pixels.size() == 4 * 4 * 4);
        CHECK(int(pixels[0]) == doctest::Approx(layer == 0 ? 64 : 128).epsilon(0.03));
        CHECK(int(pixels[4 * 4 * 4 - 4]) == int(pixels[0]));
    }
    // The renderer's last step where layouts are the application's (Vulkan): a pass that only names each layer as its
    // depth attachment hands it back as it came, and the owner can write it again.
    for (const gpu::Image image : {imported, owner}) {
        gpu::ViewDesc attach;
        attach.depthStencilAttachment.image = image;
        const gpu::View view = device.make_view(attach);
        gpu::PassDesc pass;
        pass.label = "give back";
        pass.depth = view;
        pass.format.color = gpu::PixelFormat::None;
        pass.format.depth = gpu::PixelFormat::Depth;
        pass.format.samples = 1;
        pass.depthLoad = gpu::LoadAction::Load;
        pass.depthStore = gpu::StoreAction::Store;
        gpu::CommandList& list = device.begin_commands("give back");
        list.begin_pass(pass);
        list.end_pass();
        device.submit(list);
        device.commit();
        device.destroy_view(view);
    }
    device.destroy_pipeline(pipeline);
    device.destroy_shader(shader);
    device.destroy_sampler(sampler);
    device.destroy_buffer(triangle);
    device.destroy_view(texture);
    device.destroy_image(imported);
    device.destroy_view(targetView);
    device.destroy_image(target);
    device.destroy_image(owner);
}

}  // namespace

TEST_CASE("gpu: a headset's depth image is imported and read in metres") {
    auto& g = fa::test::gfx();
    if (!g.ok) {
        MESSAGE("no GPU here (" << g.error << "): the depth import is skipped");
        return;
    }
    if (gpu::built_sokol_backend() == gpu::Backend::D3d11) {
        MESSAGE("a headset's depth is read with OpenGL and Vulkan only: Direct3D 11 is skipped");
        return;
    }
    auto made = gpu::make_device(gpu::built_sokol_backend());
    REQUIRE(made.ok());
    unpack_depth(**made);
}

TEST_CASE("gpu: a headset's depth image is imported and read in metres on Vulkan") {
    gpu::VulkanOptions options;
    options.validation = true;
    options.synchronizationValidation = true;
    auto made = gpu::make_vulkan_device(options);
    if (!made) {
        const char* required = std::getenv("FA_VULKAN_REQUIRE");
        REQUIRE_MESSAGE(!(required && std::string(required) == "1"), made.error().to_string());
        MESSAGE("vulkan: skipped, " << made.error().to_string());
        return;
    }
    unpack_depth(**made);
    for (const std::string& error : static_cast<gpu::vk::VulkanDevice&>(**made).errors()) FAIL_CHECK(error);
}

TEST_CASE("gpu: an import is checked, recorded and forgotten") {
    auto made = gpu::make_device(gpu::Backend::Recording);
    REQUIRE(made.ok());
    gpu::Device& device = **made;
    CHECK_FALSE(device.import_image(import_of(0, 8, 8, gpu::PixelFormat::Rgba8)).valid());
    CHECK_FALSE(device.import_image(import_of(1, 0, 8, gpu::PixelFormat::Rgba8)).valid());
    CHECK_FALSE(device.import_image(import_of(1, 8, 8, gpu::PixelFormat::DepthStencil)).valid());
    // A 32-bit float depth image is taken (a headset's depth layer), as a depth attachment and not a colour one.
    const gpu::Image depth = device.import_image(import_of(2, 8, 4, gpu::PixelFormat::Depth));
    REQUIRE(depth.valid());
    gpu::ViewDesc depthView;
    depthView.depthStencilAttachment.image = depth;
    const gpu::View depthTarget = device.make_view(depthView);
    CHECK(device.state(depthTarget) == gpu::ResourceState::Valid);
    device.destroy_view(depthTarget);
    device.destroy_image(depth);
    // An array of them is a depth to read (what a headset measures); no other format is taken as an array.
    gpu::ImageImport measured = import_of(1, 8, 8, gpu::PixelFormat::Depth);
    measured.layers = 2;
    CHECK(device.import_image(measured).valid());
    measured.layers = 9;
    CHECK_FALSE(device.import_image(measured).valid());
    measured.layers = 0;
    CHECK_FALSE(device.import_image(measured).valid());
    gpu::ImageImport colours = import_of(1, 8, 8, gpu::PixelFormat::Rgba8);
    colours.layers = 2;
    CHECK_FALSE(device.import_image(colours).valid());
    const gpu::Image image = device.import_image(import_of(1, 8, 4, gpu::PixelFormat::Srgb8A8));
    REQUIRE(image.valid());
    CHECK(device.state(image) == gpu::ResourceState::Valid);
    gpu::ViewDesc view;
    view.colorAttachment.image = image;
    const gpu::View target = device.make_view(view);
    CHECK(device.state(target) == gpu::ResourceState::Valid);
    device.destroy_view(target);
    device.destroy_image(image);
    CHECK(device.state(image) == gpu::ResourceState::Invalid);
    CHECK_FALSE(device.lock_queue().owns_lock());
    CHECK(device.native_extensions().empty());
}

TEST_CASE("gpu: a drawing into an imported image reaches its owner, which outlives the import") {
    auto& g = fa::test::gfx();  // the headless context a sokol device is made on
    if (!g.ok) {
        MESSAGE("no GPU here (" << g.error << "): the import into a real image is skipped");
        return;
    }
    auto made = gpu::make_device(gpu::built_sokol_backend());
    REQUIRE(made.ok());
    round_trip(**made);
}

TEST_CASE("gpu: a drawing into an imported image reaches its owner on Direct3D 12") {
    gpu::D3d12Options options;
    options.warp = true;
    auto made = gpu::make_d3d12_device(options);
    if (!made) {
        MESSAGE("d3d12: skipped, no WARP device: " << made.error().to_string());
        return;
    }
    round_trip(**made);
}

TEST_CASE("gpu: a drawing into an imported image reaches its owner on Vulkan") {
    auto made = gpu::make_vulkan_device({});
    if (!made) {
        const char* required = std::getenv("FA_VULKAN_REQUIRE");  // the Linux CI job, which has lavapipe
        REQUIRE_MESSAGE(!(required && std::string(required) == "1"), made.error().to_string());
        MESSAGE("vulkan: skipped, " << made.error().to_string());
        return;
    }
    CHECK((**made).lock_queue().owns_lock());
    round_trip(**made);
}
