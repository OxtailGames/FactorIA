// Real things in front of virtual ones, in the renderer (M124, docs/XR_MIXED_REALITY.md): where a measured sample lands
// in an eye when a turned camera with lopsided angles measured it, how much nearer than a virtual thing a real one has
// to be, and a headset's own depth image read into distances.
#include "test_util.h"

#include <array>
#include <cmath>
#include <functional>
#include <memory>
#include <utility>

#include "fa/platform/real_sense.h"
#include "gpu/device.h"
#include "render_internal.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr int kSide = 200;

// Two eyes at the origin looking down -Z, seeing through, and a card 2 m ahead that fills both.
struct Stage {
    World world;
    render::StereoView view;

    Stage() {
        const Entity eyes = make(world, "eyes");
        Camera& camera = world.add<Camera>(eyes);
        camera.projection = Projection::Perspective;
        const Entity card = make(world, "card", {0, 0, -2});
        world.get<Transform>(card)->scale = {8, 8, 0.01f};  // its front is 1.995 m away
        MeshRenderer& mesh = world.add<MeshRenderer>(card);
        mesh.mesh = "cube";
        mesh.unlit = true;
        view.head = eyes;
        view.width = view.height = kSide;
        view.eyes[0].offset = {-0.03f, 0, 0};
        view.eyes[1].offset = {0.03f, 0, 0};
        view.seeThrough.on = view.seeThrough.background = true;
    }

    // Both eyes' pictures with `frame` measured.
    std::array<Image, 2> shoot(const real_depth::Frame& frame) {
        Gfx& g = gfx();
        view.seeThrough.depth = frame;
        g.renderer.set_stereo(&view);
        g.draw(world);
        std::array<Image, 2> out;
        std::string err;
        const bool left = g.renderer.capture_eye(0, out[0], &err), right = g.renderer.capture_eye(1, out[1], &err);
        g.renderer.set_stereo(nullptr);
        REQUIRE_MESSAGE((left && right), err);
        return out;
    }

    // A measurement taken where the eyes are, straight ahead, with 90 degrees or so.
    real_depth::Frame from_the_eyes(std::shared_ptr<real_depth::Picture> picture) const {
        static std::uint64_t serial = 1000;
        picture->serial = ++serial;
        real_depth::Frame frame;
        frame.picture = std::move(picture);
        for (std::size_t n = 0; n < 2; ++n) {
            real_depth::View& v = frame.views[n];
            v.pose.position = view.eyes[n].offset;
            v.left = v.down = -0.9f;
            v.right = v.up = 0.9f;
        }
        return frame;
    }
};

std::shared_ptr<real_depth::Picture> distances(int side, const std::function<float(float u, float v)>& at) {
    auto picture = std::make_shared<real_depth::Picture>();
    picture->width = picture->height = side;
    for (int view = 0; view < 2; ++view)
        for (int y = 0; y < side; ++y)
            for (int x = 0; x < side; ++x)
                picture->meters.push_back(at((static_cast<float>(x) + 0.5f) / static_cast<float>(side),
                                             (static_cast<float>(y) + 0.5f) / static_cast<float>(side)));
    return picture;
}

int coverage(const Image& image, int x, int y) {
    return image.rgba[(static_cast<std::size_t>(y) * static_cast<std::size_t>(image.width) +
                       static_cast<std::size_t>(x)) *
                          4 +
                      3];
}

}  // namespace

TEST_CASE("real depth: a real thing hides what is 3 cm and 1.5 % farther than it, and nothing nearer than that") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Stage stage;
    // The card is 1.995 m away: hidden from 1.93 m and nearer.
    for (const auto& [meters, hidden] : {std::pair{1.8f, true}, std::pair{1.92f, true}, std::pair{1.95f, false},
                                         std::pair{2.02f, false}}) {
        CAPTURE(meters);
        const float m = meters;
        const auto eyes = stage.shoot(stage.from_the_eyes(distances(64, [m](float, float) { return m; })));
        for (const Image& eye : eyes) CHECK(coverage(eye, 100, 100) == (hidden ? 0 : 255));
    }
}

TEST_CASE("real depth: an edge lands where a turned camera with lopsided angles saw it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Stage stage;
    // Something 1 m away in the upper left quarter of what is measured, from each eye's place, turned and tilted.
    real_depth::Frame frame =
        stage.from_the_eyes(distances(128, [](float u, float v) { return u < 0.5f && v < 0.5f ? 1.0f : 0.0f; }));
    for (real_depth::View& v : frame.views) {
        v.pose.orientation = Quat::from_euler_deg({6, -12, 9});
        v.left = -0.7f;
        v.right = 0.9f;
        v.up = 0.8f;
        v.down = -0.6f;
    }
    const auto eyes = stage.shoot(frame);
    struct Spot {
        float u, v;
        bool hidden;
    };
    for (std::size_t n = 0; n < 2; ++n) {
        const real_depth::View& v = frame.views[n];
        const render::StereoEye& eye = stage.view.eyes[n];
        for (const Spot spot : {Spot{0.25f, 0.25f, true}, Spot{0.45f, 0.25f, true}, Spot{0.25f, 0.45f, true},
                                Spot{0.55f, 0.25f, false}, Spot{0.25f, 0.55f, false}, Spot{0.55f, 0.55f, false}}) {
            CAPTURE(n);
            CAPTURE(spot.u);
            CAPTURE(spot.v);
            // The point of the room that the measurement has there, and the pixel of the eye that looks at it.
            const float left = std::tan(v.left), up = std::tan(v.up);
            const Vec3 ray{left + (std::tan(v.right) - left) * spot.u, up + (std::tan(v.down) - up) * spot.v, -1.0f};
            const Vec3 seen = v.pose.position + v.pose.orientation.rotate(ray) - eye.offset;
            REQUIRE(seen.z < 0.0f);
            const float x = seen.x / -seen.z, y = seen.y / -seen.z;
            const int px = static_cast<int>((x - std::tan(eye.left)) / (std::tan(eye.right) - std::tan(eye.left)) *
                                            static_cast<float>(kSide));
            const int py = static_cast<int>((std::tan(eye.up) - y) / (std::tan(eye.up) - std::tan(eye.down)) *
                                            static_cast<float>(kSide));
            REQUIRE(px >= 0);
            REQUIRE(px < kSide);
            REQUIRE(py >= 0);
            REQUIRE(py < kSide);
            CHECK(coverage(eyes[n], px, py) == (spot.hidden ? 0 : 255));
        }
    }
}

TEST_CASE("real depth: a headset's own depth image hides virtual things, a layer for each eye") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The renderer records its frame in one list, which stays open between frames: the passes here go into it.
    render::Gpu& renderer = *RendererTestAccess::gpu(g.renderer);
    gpu::Device& device = renderer.device();
    if (device.backend() == gpu::Backend::D3d11 || device.backend() == gpu::Backend::D3d12) {
        MESSAGE("a headset's depth is read with OpenGL and Vulkan only: Direct3D is skipped");
        return;
    }
    // The runtime's array as it would hand it over: window depths of a projection from 0.1 m with no far plane, 1 m in
    // the left eye's layer and 3 m in the right's.
    gpu::ImageDesc desc;
    desc.usage.depthStencilAttachment = true;
    desc.type = gpu::ImageType::Array;
    desc.numSlices = 2;
    desc.width = desc.height = 8;
    desc.pixelFormat = gpu::PixelFormat::Depth;
    desc.sampleCount = 1;
    desc.label = "the runtime's depth";
    const gpu::Image owner = device.make_image(desc);
    REQUIRE(device.state(owner) == gpu::ResourceState::Valid);
    for (int layer = 0; layer < 2; ++layer) {
        gpu::ViewDesc attach;
        attach.depthStencilAttachment.image = owner;
        attach.depthStencilAttachment.slice = layer;
        const gpu::View view = device.make_view(attach);
        gpu::PassDesc pass;
        pass.label = "measure";
        pass.depth = view;
        pass.format.color = gpu::PixelFormat::None;
        pass.format.depth = gpu::PixelFormat::Depth;
        pass.format.samples = 1;
        pass.depthLoad = gpu::LoadAction::Clear;
        pass.depthStore = gpu::StoreAction::Store;
        pass.clearDepth = 1.0f - 0.1f / (layer == 0 ? 1.0f : 3.0f);
        gpu::CommandList& list = renderer.commands();
        list.begin_pass(pass);
        list.end_pass();
        device.destroy_view(view);
    }
    if (device.backend() == gpu::Backend::Vulkan) {  // a runtime hands it over ready to be sampled
        gpu::NativeUse read;
        read.image = owner;
        read.state = gpu::NativeState::ShaderRead;
        CHECK(renderer.commands().begin_native({&read, 1}).ok());
        CHECK(renderer.commands().end_native().ok());
    }
    const gpu::NativeImage native = device.native_image(owner);
    gpu::ImageImport import;
    import.handle = native.glTexture != 0 ? native.glTexture
                    : native.vkImage != 0
                        ? native.vkImage
                        : static_cast<std::uint64_t>(reinterpret_cast<std::uintptr_t>(
                              native.resource ? native.resource : native.texture));
    import.width = import.height = 8;
    import.format = gpu::PixelFormat::Depth;
    import.layers = 2;
    const gpu::Image imported = device.import_image(import);
    REQUIRE(imported.valid());
    gpu::ViewDesc sample;
    sample.texture.image = imported;
    const gpu::View texture = device.make_view(sample);
    REQUIRE(device.state(texture) == gpu::ResourceState::Valid);

    Stage stage;
    auto picture = std::make_shared<real_depth::Picture>();
    picture->width = picture->height = 8;
    picture->image.sample = texture.id;
    picture->nearZ = 0.1f;
    const real_depth::Frame frame = stage.from_the_eyes(std::move(picture));
    // Twice: the image is read once for each frame, though its serial stays.
    for (int i = 0; i < 2; ++i) {
        const auto eyes = stage.shoot(frame);
        CHECK(coverage(eyes[0], 100, 100) == 0);
        CHECK(coverage(eyes[1], 100, 100) == 255);
    }
    device.destroy_view(texture);
    device.destroy_image(imported);
    device.destroy_image(owner);
}
