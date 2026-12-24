// Device::import_image: an image something else made (a headset runtime's swapchain image), drawn into and left to its
// owner. The bookkeeping on the recording device; a real round trip on the sokol backend of the build.
#include "test_util.h"

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "gpu/device.h"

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

}  // namespace

TEST_CASE("gpu: an import is checked, recorded and forgotten") {
    auto made = gpu::make_device(gpu::Backend::Recording);
    REQUIRE(made.ok());
    gpu::Device& device = **made;
    CHECK_FALSE(device.import_image(import_of(0, 8, 8, gpu::PixelFormat::Rgba8)).valid());
    CHECK_FALSE(device.import_image(import_of(1, 0, 8, gpu::PixelFormat::Rgba8)).valid());
    CHECK_FALSE(device.import_image(import_of(1, 8, 8, gpu::PixelFormat::Depth)).valid());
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
    gpu::Device& device = **made;
    gpu::ImageDesc desc;
    desc.usage.colorAttachment = true;
    desc.width = 8;
    desc.height = 4;
    desc.pixelFormat = gpu::PixelFormat::Rgba8;
    desc.sampleCount = 1;
    desc.label = "the owner's image";
    const gpu::Image owner = device.make_image(desc);
    REQUIRE(device.state(owner) == gpu::ResourceState::Valid);
    const gpu::Image imported =
        device.import_image(import_of(handle_of(device, owner), 8, 4, gpu::PixelFormat::Rgba8));
    REQUIRE(imported.valid());
    gpu::ViewDesc view;
    view.colorAttachment.image = imported;
    const gpu::View target = device.make_view(view);
    REQUIRE(device.state(target) == gpu::ResourceState::Valid);

    gpu::PassDesc pass;
    pass.label = "into the import";
    pass.color = target;
    pass.format.color = gpu::PixelFormat::Rgba8;
    pass.colorLoad = gpu::LoadAction::Clear;
    pass.clearColor = {0.2f, 0.4f, 0.6f, 1.0f};
    gpu::CommandList& list = device.begin_commands("import");
    list.begin_pass(pass);
    list.end_pass();
    device.submit(list);
    device.commit();
    device.destroy_view(target);
    device.destroy_image(imported);  // forgets it: the owner's image is still there, with what was drawn

    std::vector<std::uint8_t> pixels;
    REQUIRE(device.read_image_rgba8(owner, 8, 4, pixels).ok());
    REQUIRE(pixels.size() == 8 * 4 * 4);
    CHECK(int(pixels[0]) == doctest::Approx(51).epsilon(0.03));
    CHECK(int(pixels[1]) == doctest::Approx(102).epsilon(0.03));
    CHECK(int(pixels[2]) == doctest::Approx(153).epsilon(0.03));
    device.destroy_image(owner);
}
