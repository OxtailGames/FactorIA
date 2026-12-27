// Foveated shading of a headset's eyes (docs/XR.md, "Foveation"): the rate image's rings (src/foveation.h) and, on the
// RecordingDevice, that only the eyes' scene passes are drawn with it.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "foveation.h"
#include "gpu/recording_device.h"
#include "render_internal.h"

using namespace fa;
using namespace fa::test;

namespace {

render::StereoEye eye_of(float leftDeg, float rightDeg, float upDeg, float downDeg) {
    render::StereoEye e;
    e.left = radians(leftDeg);
    e.right = radians(rightDeg);
    e.up = radians(upDeg);
    e.down = radians(downDeg);
    return e;
}

int count_of(const std::vector<std::uint8_t>& rates, std::uint8_t rate) {
    return int(std::count(rates.begin(), rates.end(), rate));
}

struct Rig {
    Renderer renderer;
    gpu::RecordingDevice* dev = nullptr;
    explicit Rig(bool rateImages) {
        gfx();  // the project root of the process
        gpu::RecordingDevice probe;
        gpu::DeviceInit init;
        init.recordingDefaultCaps = false;
        init.recordingFeatures = probe.features();
        init.recordingLimits = probe.limits();
        init.recordingFeatures.shadingRateImage = rateImages;
        init.recordingLimits.shadingRateTile = rateImages ? 16 : 0;
        init.recordingLimits.shadingRateMaxSide = rateImages ? 4 : 0;
        auto made = gpu::make_device(gpu::Backend::Recording, init);
        REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
        dev = dynamic_cast<gpu::RecordingDevice*>(made.value().get());
        RendererDeviceAccess::set_next_device(std::move(made.value()));
        RendererDesc d;
        d.designWidth = 160;
        d.designHeight = 96;
        d.headless = true;
        d.backend = GpuBackend::Recording;
        std::string error;
        const bool ok = renderer.init(d, gfx().gpu.environment(), &error);
        RendererDeviceAccess::set_next_device(nullptr);
        REQUIRE_MESSAGE(ok, error);
    }
    ~Rig() { renderer.shutdown(); }
    Rig(const Rig&) = delete;
    Rig& operator=(const Rig&) = delete;

    void frame(World& w) {
        renderer.update(w);
        renderer.begin_frame();
        renderer.render_world(w, 0.0f);
        renderer.end_frame();
    }
    std::vector<std::string> passes(const char* with) const {
        std::vector<std::string> out;
        for (const gpu::RecordedCommand& c : dev->commands())
            if (c.kind == gpu::CommandKind::BeginPass && c.text.find(with) != std::string::npos) out.push_back(c.text);
        return out;
    }
    int writes(int width, int height) const {
        const std::string size = std::to_string(width) + "x" + std::to_string(height);
        int n = 0;
        for (const gpu::RecordedCommand& c : dev->commands())
            n += c.kind == gpu::CommandKind::WriteImage && c.text.find(size) != std::string::npos ? 1 : 0;
        return n;
    }
};

}  // namespace

TEST_CASE("foveation: where an eye looks in its picture, straight ahead or along the gaze") {
    const render::StereoEye square = eye_of(-45, 45, 45, -45);
    CHECK(render::foveation_centre(square, std::nullopt).x == doctest::Approx(0.5f));
    CHECK(render::foveation_centre(square, std::nullopt).y == doctest::Approx(0.5f));
    // A lens wider to the outside: straight ahead is not the middle of the picture.
    const Vec2 lopsided = render::foveation_centre(eye_of(-50, 40, 45, -45), std::nullopt);
    CHECK(lopsided.x ==
          doctest::Approx(std::tan(radians(50.0f)) / (std::tan(radians(50.0f)) + std::tan(radians(40.0f)))));
    CHECK(lopsided.y == doctest::Approx(0.5f));
    // Half way to the right edge and to the bottom edge of a 90 degree picture.
    const Vec2 gazed = render::foveation_centre(square, Vec3{0.5f, -0.5f, -1.0f});
    CHECK(gazed.x == doctest::Approx(0.75f));
    CHECK(gazed.y == doctest::Approx(0.75f));
    // A gaze far off stays on the picture, and one that points behind is no gaze.
    CHECK(render::foveation_centre(square, Vec3{9.0f, 9.0f, -1.0f}).x == 1.0f);
    CHECK(render::foveation_centre(square, Vec3{9.0f, 9.0f, -1.0f}).y == 0.0f);
    CHECK(render::foveation_centre(square, Vec3{1.0f, 0.0f, 1.0f}).x == doctest::Approx(0.5f));
}

TEST_CASE("foveation: the rate image's rings grow coarser with the level and keep the middle whole") {
    constexpr int kSide = 1600, kTile = 16, kAcross = kSide / kTile;
    const std::vector<Vec2> middle{Vec2{800, 800}};
    std::vector<std::uint8_t> rates;
    int coarse[4] = {};
    for (int level = 0; level <= 3; ++level) {
        render::foveation_rates(level, kSide, kSide, kTile, 4, middle, rates);
        REQUIRE(rates.size() == std::size_t(kAcross * kAcross));
        CHECK(rates[std::size_t(50 * kAcross + 50)] == gpu::kShadingRate1x1);
        coarse[level] = int(rates.size()) - count_of(rates, gpu::kShadingRate1x1);
        const std::uint8_t corner = level == 0   ? gpu::kShadingRate1x1
                                    : level == 1 ? gpu::kShadingRate2x2
                                                 : gpu::kShadingRate4x4;
        CHECK(rates.front() == corner);
        CHECK(rates.back() == corner);
    }
    CHECK(coarse[0] == 0);
    CHECK(coarse[1] > 0);
    CHECK(coarse[2] > coarse[1]);
    CHECK(coarse[3] > coarse[2]);
    render::foveation_rates(3, kSide, kSide, kTile, 2, middle, rates);
    CHECK(count_of(rates, gpu::kShadingRate4x4) == 0);
    CHECK(rates.front() == gpu::kShadingRate2x2);
    // Both eyes side by side: each half has its own centre, and two centres mirrored give a mirrored image.
    const std::vector<Vec2> two{Vec2{480, 400}, Vec2{1120, 400}};
    render::foveation_rates(2, 1600, 800, kTile, 4, two, rates);
    REQUIRE(rates.size() == std::size_t(100 * 50));
    for (int row = 0; row < 50; ++row)
        for (int column = 0; column < 50; ++column)
            REQUIRE(rates[std::size_t(row * 100 + column)] == rates[std::size_t(row * 100 + 99 - column)]);
    CHECK(rates[std::size_t(25 * 100 + 30)] == gpu::kShadingRate1x1);
    CHECK(rates[std::size_t(25 * 100 + 70)] == gpu::kShadingRate1x1);
    // A side that is no multiple of the tile has a tile for what is left, and nothing is made of nothing.
    render::foveation_rates(1, 17, 33, kTile, 4, middle, rates);
    CHECK(rates.size() == 6u);
    render::foveation_rates(1, 0, 33, kTile, 4, middle, rates);
    CHECK(rates.empty());
}

TEST_CASE("foveation: only the eyes' scene passes are drawn at a rate, and only on a GPU that has it") {
    World world;
    const Entity camera = world.create("head");
    world.add<Camera>(camera).projection = Projection::Perspective;
    const Entity box = world.create("box");
    world.add<Transform>(box).position = {0, 0, -3};
    world.add<MeshRenderer>(box);

    render::StereoView eyes;
    eyes.head = camera;
    eyes.width = 320;
    eyes.height = 256;
    eyes.passes = render::StereoPasses::Two;
    for (int i = 0; i < 2; ++i) {
        eyes.eyes[std::size_t(i)] = eye_of(-45, 45, 45, -45);
        eyes.eyes[std::size_t(i)].offset = {i == 0 ? -0.03f : 0.03f, 0, 0};
    }

    Rig rig(true);
    CHECK(rig.renderer.foveation_block().empty());
    rig.renderer.set_stereo(&eyes);
    rig.frame(world);
    CHECK(rig.passes("shading-rate").empty());  // off
    CHECK(rig.renderer.stats().foveation == 0);

    eyes.foveation = 2;
    rig.renderer.set_stereo(&eyes);
    rig.dev->clear_commands();
    rig.frame(world);
    CHECK(rig.renderer.stats().foveation == 2);
    const std::vector<std::string> rated = rig.passes("shading-rate");
    INFO(rig.dev->stream_text());
    CHECK(rated.size() == 2);                     // one scene pass per eye
    CHECK(rig.passes("").size() > rated.size());  // and passes at every pixel: shadows, the copy to the window...
    CHECK(rig.writes(20, 16) == 2);               // 320x256 in 16 pixel tiles, one image per eye

    // The same eyes again write nothing; a gaze that moves where they look writes both again.
    rig.dev->clear_commands();
    rig.frame(world);
    CHECK(rig.passes("shading-rate").size() == 2);
    CHECK(rig.writes(20, 16) == 0);
    eyes.gaze = Vec3{0.4f, 0.0f, -1.0f};
    rig.renderer.set_stereo(&eyes);
    rig.dev->clear_commands();
    rig.frame(world);
    CHECK(rig.writes(20, 16) == 2);
    CHECK(rig.dev->errors().empty());

    Rig plain(false);
    CHECK(plain.renderer.foveation_block().find("Vulkan") != std::string::npos);
    plain.renderer.set_stereo(&eyes);
    plain.frame(world);
    CHECK(plain.passes("shading-rate").empty());
    CHECK(plain.renderer.stats().foveation == 0);
}

TEST_CASE("foveation: what is drawn over the whole opaque picture inside a scene pass is shaded at every pixel") {
    World world;
    const Entity camera = world.create("head");
    world.add<Camera>(camera).projection = Projection::Perspective;
    const Entity box = world.create("box");
    world.add<Transform>(box).position = {0, 0, -3};
    world.add<MeshRenderer>(box);
    const Entity glass = world.create("glass");  // blended: drawn after the full-screen effects, at the rate again
    world.add<Transform>(glass).position = {0.4f, 0, -2};
    world.add<MeshRenderer>(glass).color.a = 0.5f;
    const Entity effects = world.create("effects");
    PostProcess& post = world.add<PostProcess>(effects);
    post.ssaoEnabled = true;
    post.fogEnabled = true;

    render::StereoView eyes;
    eyes.head = camera;
    eyes.width = 320;
    eyes.height = 256;
    eyes.passes = render::StereoPasses::Two;
    eyes.foveation = 2;
    for (int i = 0; i < 2; ++i) eyes.eyes[std::size_t(i)] = eye_of(-45, 45, 45, -45);

    Rig rig(true);
    rig.renderer.set_stereo(&eyes);
    rig.frame(world);
    rig.dev->clear_commands();
    rig.frame(world);
    INFO(rig.dev->stream_text());

    int rated = 0, atRate = 0, atFull = 0, afterFull = 0;
    bool inRated = false, full = false, hadFull = false;
    std::vector<std::string> fullPipelines;
    std::string pipeline;
    for (const gpu::RecordedCommand& c : rig.dev->commands()) {
        if (c.kind == gpu::CommandKind::BeginPass) {
            inRated = c.text.find("shading-rate") != std::string::npos;
            rated += inRated ? 1 : 0;
            full = hadFull = false;
        } else if (c.kind == gpu::CommandKind::EndPass) {
            inRated = false;
        } else if (c.kind == gpu::CommandKind::SetFullRate) {
            CHECK(inRated);  // never asked for in a pass without a rate
            full = !c.text.empty() && c.text.back() == '1';
            hadFull = hadFull || full;
        } else if (c.kind == gpu::CommandKind::SetPipeline) {
            pipeline = c.text;
        } else if (c.kind == gpu::CommandKind::Draw && inRated) {
            if (full)
                fullPipelines.push_back(pipeline);
            else
                (hadFull ? afterFull : atRate) += 1;
            atFull += full ? 1 : 0;
        }
    }
    CHECK(rated == 2);
    CHECK(atFull == 4);     // the ambient occlusion and the fog, for each eye
    CHECK(atRate >= 2);     // the opaque box of each eye
    CHECK(afterFull >= 2);  // and the blended one, after the switch back
    for (const std::string& name : fullPipelines)
        CHECK_MESSAGE((name.find("ssao") != std::string::npos || name.find("fog") != std::string::npos), name);
    CHECK(rig.dev->errors().empty());
}
