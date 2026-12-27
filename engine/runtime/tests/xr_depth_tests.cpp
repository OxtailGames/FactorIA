// The depth of a headset's eyes through the whole engine (docs/design/XR.md, "Layers"), against the simulated OpenXR
// runtime: what is chained to the projection views, the values of the depth written, when there is none and why, and
// what it costs where it is not used.
#include <doctest.h>

#if defined(FA_XR_FAKE_MANIFEST)

#include <algorithm>

#include "xr_images_harness.h"

namespace {

constexpr const char* kDepthExtension = "XR_KHR_composition_layer_depth";

// The two cards of Game stand 2 units ahead of the head, their front faces at 1.995.
constexpr float kCard = 1.995f;

const fa_xr_fake::Control& with_depth(const char* api = "XR_KHR_D3D11_enable") {
    const fa_xr_fake::Control& runtime = simulated(api);
    runtime.extension(kDepthExtension, 1);
    return runtime;
}

// The window depth of a point `view` units in front of the eye, between planes at `nearZ` and `farZ`.
float window_depth(float view, float nearZ, float farZ) { return farZ / (farZ - nearZ) * (1.0f - nearZ / view); }

Json depth_info(Engine& e) {
    const Json info = call(e, "xr.info");
    REQUIRE(info.contains("depthLayer"));
    return info.at("depthLayer");
}

bool pass_drawn(Engine& e, const std::string& name) {
    const Json report = e.renderer()->frame_graph_report();
    REQUIRE(report.contains("graph"));
    const Json& order = report.at("graph").at("order");
    return std::any_of(order.begin(), order.end(), [&](const Json& one) { return one == name; });
}

}  // namespace

TEST_CASE("xr depth: each view of the projection layer carries the depth of its picture") {
    Game game("auto", R"("Transform":{},"XROrigin":{"nearClip":0.1,"farClip":50})", R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(runtime.calls("xrCreateSwapchain") == 4);  // two eyes and the depth of each
    fa_xr_fake::DepthInfo left, right;
    REQUIRE(runtime.depth(0, &left));
    REQUIRE(runtime.depth(1, &right));
    for (const fa_xr_fake::DepthInfo& one : {left, right}) {
        CHECK(one.minDepth == 0.0f);
        CHECK(one.maxDepth == 1.0f);
        CHECK(one.nearZ == doctest::Approx(0.1f));
        CHECK(one.farZ == doctest::Approx(50.0f));
        CHECK(one.rectWidth == kEye);
        CHECK(one.rectHeight == kEye);
        CHECK(one.format == 40);  // 32-bit float depth
    }
    CHECK(left.image != right.image);
    CHECK(pass_drawn(e, "eye-depth:0"));
    CHECK(pass_drawn(e, "eye-depth:1"));
    const Json info = depth_info(e);
    CHECK(info.value("setting", "") == "prepass");
    CHECK(info.value("sent", false));
    CHECK_FALSE(info.contains("why"));
    CHECK(call(e, "xr.info").value("stereoPasses", "") == "twoPass");

    if (owner.device->features().compute) {
        for (int eye = 0; eye < 2; ++eye) {
            std::vector<float> depth;
            int width = 0, height = 0;
            std::string err;
            REQUIRE_MESSAGE(e.renderer()->capture_eye_depth(eye, depth, width, height, &err), err);
            REQUIRE(width == kEye);
            REQUIRE(height == kEye);
            const float card = window_depth(kCard, 0.1f, 50.0f);
            int cards = 0, empty = 0;
            for (const float d : depth) {
                cards += std::abs(d - card) < 0.0005f ? 1 : 0;
                empty += d == 1.0f ? 1 : 0;
            }
            CHECK(cards > 100);                   // the two cards, where nothing else is in front
            CHECK(empty > 1000);                  // nothing drawn: the far plane
            CHECK(cards + empty == kEye * kEye);  // and nothing else in this scene
        }
    }
    CHECK(std::string(runtime.violations()) == "");
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr depth: the panel drawn in the eyes has its own distance where its items cover") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"depthLayer":"prepass")");
    // A red square of the screen UI, on a panel 2 units ahead that is drawn into the eyes: nothing else in the scene.
    game.put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"player","components":{"Transform":{},
          "XROrigin":{"uiDistance":2,"uiLayer":"off","nearClip":0.1,"farClip":50}},"children":[
          {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"}}}]},
        {"id":"solid","components":{"Transform":{"position":[100,100]},
          "Sprite":{"size":[60,60],"space":"screen","color":"#ff2010"}}}]})");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(pass_drawn(e, "ui-panel-depth:0"));
    CHECK(pass_drawn(e, "ui-panel-depth:1"));
    if (owner.device->features().compute) {
        for (int eye = 0; eye < 2; ++eye) {
            CAPTURE(eye);
            Image picture;
            std::vector<float> depth;
            int width = 0, height = 0;
            std::string err;
            REQUIRE_MESSAGE(e.renderer()->capture_eye(eye, picture, &err), err);
            REQUIRE_MESSAGE(e.renderer()->capture_eye_depth(eye, depth, width, height, &err), err);
            REQUIRE(picture.width == width);
            REQUIRE(picture.height == height);
            const float panel = window_depth(2.0f, 0.1f, 50.0f);
            int red = 0, redWithout = 0, atPanel = 0, empty = 0;
            for (std::size_t i = 0; i < depth.size(); ++i) {
                const bool isRed = picture.rgba[i * 4] > 200 && picture.rgba[i * 4 + 1] < 80;
                const bool there = std::abs(depth[i] - panel) < 0.0005f;
                red += isRed ? 1 : 0;
                redWithout += isRed && !there ? 1 : 0;
                atPanel += there ? 1 : 0;
                empty += depth[i] == 1.0f ? 1 : 0;
            }
            CHECK(red > 100);
            CHECK(redWithout * 20 < red);           // every pixel of the square, edges aside
            CHECK(atPanel < red + red / 4);         // and nothing much beyond it
            CHECK(atPanel + empty == kEye * kEye);  // the rest is as far as it was
        }
    }
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr depth: a prepass is drawn under MSAA too") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"depthLayer":"prepass","msaa":4)");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    fa_xr_fake::DepthInfo depth;
    // Before the assertion: doctest holds its lock while it writes a message, and depth_info asserts too.
    const std::string state = depth_info(e).dump();
    REQUIRE_MESSAGE(runtime.depth(1, &depth), state);
    CHECK(pass_drawn(e, "eye-depth:0"));
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr depth: the planes are metres of the room however large the player is") {
    Game game("auto", R"("Transform":{"scale":[2,2,2]},"XROrigin":{"nearClip":0.1,"farClip":50})",
              R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    fa_xr_fake::DepthInfo depth;
    REQUIRE(runtime.depth(0, &depth));
    CHECK(depth.nearZ == doctest::Approx(0.1f));
    CHECK(depth.farZ == doctest::Approx(50.0f));
}

TEST_CASE("xr depth: auto sends the depth a frame draws for its effects and no other") {
    const fa_xr_fake::Control& runtime = with_depth();
    {
        Game game("auto");
        Owner owner;
        XR_GAME(e, game, game.config(render::XrApi::D3d11));
        if (!connect(e, runtime, owner)) return;
        frames(e, 8);
        CHECK(runtime.calls("xrCreateSwapchain") == 2);
        fa_xr_fake::DepthInfo depth;
        CHECK_FALSE(runtime.depth(0, &depth));
        CHECK_FALSE(pass_drawn(e, "eye-depth:0"));
        CHECK_FALSE(pass_drawn(e, "prepass"));
        const Json info = depth_info(e);
        CHECK(info.value("setting", "") == "auto");
        CHECK_FALSE(info.value("sent", true));
        CHECK(info.value("why", "").find("\"prepass\"") != std::string::npos);
        CHECK(std::string(runtime.violations()) == "");
        call(e, "xr.stop");
        frames(e, 10);
        CHECK(runtime.liveHandles() == 0);
    }
    // Ambient occlusion reads the depth of the scene: the prepass is drawn anyway, and its depth goes with the picture.
    with_depth();
    Game game("auto");
    game.put("main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"player","components":{"Transform":{},"XROrigin":{}},"children":[
          {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"},
            "PostProcess":{"ssaoEnabled":true}}}]},
        {"id":"red","components":{"Transform":{"position":[0,1.6,-2]},"MeshRenderer":{"mesh":"cube"}}}]})");
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    fa_xr_fake::DepthInfo depth;
    // Before the assertion: doctest holds its lock while it writes a message, and depth_info asserts too.
    const std::string state = depth_info(e).dump();
    REQUIRE_MESSAGE(runtime.depth(0, &depth), state);
    CHECK(depth_info(e).value("sent", false));
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr depth: nothing is made where it is off, the runtime has no extension or takes no such image") {
    struct Case {
        const char* what;
        const char* xr;
        bool extension;
        bool formats;
        const char* why;
    };
    const Case cases[] = {
        {"off", R"(,"depthLayer":"off")", true, false, "off"},
        {"no extension", R"(,"depthLayer":"prepass")", false, false, "XR_KHR_composition_layer_depth"},
        {"no depth format", R"(,"depthLayer":"prepass")", true, true, "32-bit float depth"},
    };
    for (const Case& one : cases) {
        CAPTURE(one.what);
        const fa_xr_fake::Control& runtime = simulated();
        if (one.extension) runtime.extension(kDepthExtension, 1);
        const std::int64_t colour[] = {29};
        if (one.formats) runtime.formats(colour, 1);
        Game game("auto", R"("Transform":{},"XROrigin":{})", one.xr);
        Owner owner;
        XR_GAME(e, game, game.config(render::XrApi::D3d11));
        if (!connect(e, runtime, owner)) return;
        frames(e, 8);
        CHECK(runtime.calls("xrCreateSwapchain") == 2);
        CHECK_FALSE(pass_drawn(e, "eye-depth:0"));
        CHECK_FALSE(pass_drawn(e, "prepass"));
        fa_xr_fake::DepthInfo depth;
        CHECK_FALSE(runtime.depth(0, &depth));
        const Json info = depth_info(e);
        CHECK_FALSE(info.value("sent", true));
        CHECK_MESSAGE(info.value("why", "").find(one.why) != std::string::npos, info.dump());
        const bool onePass = e.renderer()->supports("singlePassStereo");
        CHECK(call(e, "xr.info").value("stereoPasses", "") == (onePass ? "onePass" : "twoPass"));
        CHECK(std::string(runtime.violations()) == "");
    }
}

TEST_CASE("xr depth: a headset that stopped taking images takes no depth either, and xr.info says why") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(depth_info(e).value("sent", false));

    runtime.fail("xrAcquireSwapchainImage", openxr::XR_ERROR_RUNTIME_FAILURE, 0, 1000);
    frames(e, 8);
    const Json stopped = depth_info(e);
    CHECK_FALSE(stopped.value("sent", true));
    CHECK_MESSAGE(stopped.value("why", "").find("no more images") != std::string::npos, stopped.dump());
    CHECK_FALSE(pass_drawn(e, "eye-depth:0"));  // nothing is drawn for it any more

    runtime.fail("xrAcquireSwapchainImage", 0, 0, 0);
    call(e, "xr.stop");
    frames(e, 10);
    call(e, "xr.start");
    frames(e, 8);
    CHECK(depth_info(e).value("sent", false));
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr depth: Vulkan sends the depth of each eye too") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = with_depth("XR_KHR_vulkan_enable2");
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::Vulkan, "vulkan"));
    if (!vulkan_engine(e) || !connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(depth_info(e).value("sent", false));
    CHECK(runtime.calls("xrCreateSwapchain") == 4);
    fa_xr_fake::DepthInfo left, right;
    CHECK(runtime.depth(0, &left));
    CHECK(runtime.depth(1, &right));
    CHECK(left.image != right.image);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr depth: a refused depth swapchain leaves the pictures without it") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    // The eyes' two swapchains are made with the session; the next one is the first depth.
    runtime.fail("xrCreateSwapchain", openxr::XR_ERROR_FEATURE_UNSUPPORTED, 2, 100);
    frames(e, 8);
    CHECK(runtime.calls("xrCreateSwapchain") == 3);  // asked once, not again
    fa_xr_fake::DepthInfo depth;
    CHECK_FALSE(runtime.depth(0, &depth));
    CHECK(runtime.calls("projectionLayer") > 3);
    const Json info = depth_info(e);
    CHECK_FALSE(info.value("sent", true));
    CHECK_MESSAGE(info.value("why", "").find("no depth swapchain") != std::string::npos, info.dump());
    CHECK(std::string(runtime.violations()) == "");
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr depth: a session lost with its depth swapchains leaves nothing behind") {
    Game game("auto", R"("Transform":{},"XROrigin":{})", R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = with_depth();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    fa_xr_fake::DepthInfo depth;
    REQUIRE(runtime.depth(0, &depth));
    runtime.act("lossPending", 0);
    frames(e, 10);
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
    CHECK(std::string(runtime.violations()) == "");
}

#endif
