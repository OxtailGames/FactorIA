// The layers over a headset's eyes through the whole engine (docs/design/XR.md, "Layers"), against the simulated OpenXR
// runtime: the panel of the screen-space items as a quad, its fallbacks, and what it costs where it is not used.
#include <doctest.h>

#if defined(FA_XR_FAKE_MANIFEST)

#include "xr_images_harness.h"
#include "xr_layers.h"

namespace {

// The screen-space items of these games, on a 200 x 200 design: an opaque red square and a white one at half alpha.
const char* kItems = R"(,
    {"id":"solid","components":{"Transform":{"position":[60,60]},
      "Sprite":{"size":[40,40],"space":"screen","color":"#ff2010"}}},
    {"id":"half","components":{"Transform":{"position":[140,140]},
      "Sprite":{"size":[40,40],"space":"screen","color":"#ffffff80"}}})";

struct PanelGame : Game {
    // `origin`: the members of the XROrigin; `items`: entities beside the player, each with its leading comma.
    explicit PanelGame(const std::string& origin = R"("uiDistance":2)", const std::string& items = kItems,
                       const char* start = "auto", const std::string& transform = "{}", const char* xrExtra = "")
        : Game(start, R"("Transform":{},"XROrigin":{})", xrExtra) {
        put("main.scene.json", std::string(R"({"format":"factoria.scene/1","entities":[
            {"id":"player","components":{"Transform":)") +
                                   transform + R"(,"XROrigin":{)" + origin + R"(}},"children":[
              {"id":"head","components":{"Transform":{"position":[0,1.6,0]},"Camera":{"projection":"perspective"}}}]},
            {"id":"wall","components":{"Transform":{"position":[0,1.6,-9]},"MeshRenderer":{"mesh":"cube"}}})" +
                                   items + "]}");
    }
};

std::vector<fa_xr_fake::LayerInfo> layers(const fa_xr_fake::Control& runtime) {
    std::vector<fa_xr_fake::LayerInfo> out(static_cast<std::size_t>(runtime.layerCount()));
    for (std::size_t i = 0; i < out.size(); ++i) REQUIRE(runtime.layer(static_cast<int>(i), &out[i]));
    return out;
}

bool read(const Owner& owner, std::uint64_t handle, Image& out) {
    for (const Owner::Made& made : owner.images) {
        if (made.handle != handle) continue;
        std::vector<std::uint8_t> pixels;
        const Result<void> r = owner.device->read_image_rgba8(made.image, made.width, made.height, pixels);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
        out.width = made.width;
        out.height = made.height;
        out.rgba = std::move(pixels);
        return true;
    }
    return false;
}

std::array<int, 4> pixel(const Image& image, int x, int y) {
    const std::size_t at = static_cast<std::size_t>(y * image.width + x) * 4;
    return {image.rgba[at], image.rgba[at + 1], image.rgba[at + 2], image.rgba[at + 3]};
}

// The red square as an eye has it (drawn into the eyes, not as a layer).
int red_pixels(Engine& e) {
    Image eye;
    std::string err;
    REQUIRE_MESSAGE(e.renderer()->capture_eye(0, eye, &err), err);
    return count(eye).red;
}

void check_place(const fa_xr_fake::LayerInfo& layer, Vec3 position, float yawDegrees) {
    CHECK(layer.position[0] == doctest::Approx(position.x).epsilon(0.001));
    CHECK(layer.position[1] == doctest::Approx(position.y).epsilon(0.001));
    CHECK(layer.position[2] == doctest::Approx(position.z).epsilon(0.001));
    const Quat q = Quat::from_euler_deg({0, yawDegrees, 0});
    CHECK(std::abs(layer.orientation[0] * q.x + layer.orientation[1] * q.y + layer.orientation[2] * q.z +
                   layer.orientation[3] * q.w) == doctest::Approx(1.0f).epsilon(0.001));
}

}  // namespace

TEST_CASE("xr layers: the panel is a quad over the eyes, where and as large as the one drawn in them") {
    PanelGame game;
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(runtime.calls("xrCreateSwapchain") == 3);  // two eyes and the panel
    const std::vector<fa_xr_fake::LayerInfo> sent = layers(runtime);
    REQUIRE(sent.size() == 2);
    CHECK(sent[0].type == openxr::XR_TYPE_COMPOSITION_LAYER_PROJECTION);
    CHECK(sent[1].type == openxr::XR_TYPE_COMPOSITION_LAYER_QUAD);
    CHECK(sent[1].flags == openxr::XR_COMPOSITION_LAYER_BLEND_TEXTURE_SOURCE_ALPHA_BIT);
    CHECK(sent[1].eyeVisibility == openxr::XR_EYE_VISIBILITY_BOTH);
    check_place(sent[1], {0, 1.6f, -2}, 0);  // uiDistance ahead, at heightWithoutFloor
    CHECK(sent[1].width == doctest::Approx(2.4f));
    CHECK(sent[1].height == doctest::Approx(2.4f));  // the design is square
    CHECK(sent[1].rectWidth == 200);
    CHECK(sent[1].rectHeight == 200);
    const Json info = call(e, "xr.info");
    REQUIRE(info.contains("uiLayer"));
    CHECK(info.at("uiLayer").value("setting", "") == "auto");
    CHECK(info.at("uiLayer").value("drawn", "") == "layer");
    CHECK_FALSE(info.at("uiLayer").contains("why"));
    CHECK(red_pixels(e) == 0);  // the eyes have no panel of their own

    // What the compositor blends: colour premultiplied by alpha in linear light, stored as sRGB.
    Image panel;
    REQUIRE(read(owner, sent[1].image, panel));
    CHECK(pixel(panel, 5, 5) == std::array<int, 4>{0, 0, 0, 0});
    const std::array<int, 4> solid = pixel(panel, 60, 60), half = pixel(panel, 140, 140);
    CHECK(solid[0] >= 253);
    CHECK(std::abs(solid[1] - 0x20) <= 2);
    CHECK(std::abs(solid[2] - 0x10) <= 2);
    CHECK(solid[3] == 255);
    CHECK(std::abs(half[3] - 128) <= 2);
    CHECK(std::abs(half[0] - 188) <= 3);  // half of white's light, not half of its byte
    CHECK(std::string(runtime.violations()) == "");
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
}

TEST_CASE("xr layers: the panel follows the recentre and leaves the origin's place and scale to the runtime") {
    PanelGame game(R"("uiDistance":2)", kItems, "auto", R"({"position":[3,0,1],"rotation":[0,90,0],"scale":[2,2,2]})");
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    const float at[3] = {0.1f, 1.6f, 0.2f}, still[3] = {0, 0, 0};
    runtime.head(at, 30.0f, still, 0.0f);
    frames(e, 8);
    std::vector<fa_xr_fake::LayerInfo> sent = layers(runtime);
    REQUIRE(sent.size() == 2);
    check_place(sent[1], {0, 1.6f, -2}, 0);
    CHECK(sent[1].width == doctest::Approx(2.4f));
    call(e, "xr.recenter");
    frames(e, 4);
    sent = layers(runtime);
    REQUIRE(sent.size() == 2);
    check_place(sent[1], {0.1f - 2.0f * 0.5f, 1.6f, 0.2f - 2.0f * 0.8660254f}, 30);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr layers: the panel goes back into the eyes, with the reason, when it cannot be a layer") {
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    struct Case {
        const char* origin;
        std::string items;
        const char* why;
    };
    const Case cases[] = {
        {R"("uiDistance":2,"uiLayer":"off")", kItems, "uiLayer is off"},
        {R"("uiDistance":2)", std::string(kItems) + R"(,{"id":"shade","components":{"Transform":{"position":[100,20]},
             "Sprite":{"size":[20,20],"space":"screen","color":"#808080","blend":"multiply"}}})",
         "multipl"},
    };
    for (const Case& c : cases) {
        CAPTURE(c.why);
        PanelGame game(c.origin, c.items);
        simulated();
        Owner mine;
        XR_GAME(e, game, game.config(render::XrApi::D3d11));
        if (!connect(e, runtime, mine)) return;
        frames(e, 8);
        CHECK(runtime.calls("xrCreateSwapchain") == 2);
        CHECK(runtime.calls("quadLayer") == 0);
        CHECK(layers(runtime).size() == 1);
        const Json info = call(e, "xr.info").at("uiLayer");
        CHECK(info.value("drawn", "") == "eyes");
        CHECK(info.value("why", "").find(c.why) != std::string::npos);
        CHECK(red_pixels(e) > 50);
    }
}

TEST_CASE("xr layers: no screen-space item, no panel distance and a simulated headset make nothing") {
    const fa_xr_fake::Control& runtime = simulated();
    for (const bool distance : {false, true}) {
        CAPTURE(distance);
        PanelGame game(distance ? R"("uiDistance":2)" : "", distance ? "" : kItems);
        simulated();
        Owner owner;
        XR_GAME(e, game, game.config(render::XrApi::D3d11));
        if (!connect(e, runtime, owner)) return;
        frames(e, 8);
        CHECK(runtime.calls("xrCreateSwapchain") == 2);
        CHECK(layers(runtime).size() == 1);
        const Json info = call(e, "xr.info").at("uiLayer");
        CHECK(info.value("drawn", "") == "none");
        CHECK(info.value("why", "").find(distance ? "no screen-space item" : "uiDistance is 0") != std::string::npos);
    }
    PanelGame game(R"("uiDistance":2)", kItems, "off");
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    call(e, "xr.simulate");
    frames(e, 4);
    const Json info = call(e, "xr.info").at("uiLayer");
    CHECK(info.value("why", "").find("simulated") != std::string::npos);
}

TEST_CASE("xr layers: a runtime that refuses the panel's swapchain leaves it in the eyes until XR starts again") {
    PanelGame game;
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    runtime.fail("xrCreateSwapchain", openxr::XR_ERROR_RUNTIME_FAILURE, 2, 1);
    frames(e, 8);
    CHECK(runtime.calls("quadLayer") == 0);
    CHECK(runtime.calls("projectionLayer") > 0);     // the eyes go on
    CHECK(runtime.calls("xrCreateSwapchain") == 3);  // asked once, not every frame
    const Json info = call(e, "xr.info").at("uiLayer");
    CHECK(info.value("drawn", "") == "eyes");
    CHECK(info.value("why", "").find("xrCreateSwapchain") != std::string::npos);
    CHECK(red_pixels(e) > 50);
    CHECK(std::string(runtime.violations()) == "");
    call(e, "xr.stop");
    frames(e, 10);
    CHECK(runtime.liveHandles() == 0);
    call(e, "xr.start");
    frames(e, 8);
    CHECK(runtime.calls("quadLayer") > 0);
}

TEST_CASE("xr layers: a session lost with the panel's swapchain alive destroys it and makes it again") {
    PanelGame game;
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    for (const char* loss : {"lossPending", "instanceLoss"}) {
        CAPTURE(loss);
        frames(e, 8);
        const int quads = runtime.calls("quadLayer");
        REQUIRE(quads > 0);
        runtime.act(loss, 0);
        frames(e, 6);
        CHECK(runtime.liveHandles() == 0);
        call(e, "xr.start");
        frames(e, 8);
        CHECK(runtime.calls("quadLayer") > quads);
    }
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr layers: the depth and the panel go up together, in order, and a lost session takes both") {
    PanelGame game(R"("uiDistance":2)", kItems, "auto", "{}", R"(,"depthLayer":"prepass")");
    const fa_xr_fake::Control& runtime = simulated();
    runtime.extension("XR_KHR_composition_layer_depth", 1);
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    int made = runtime.calls("xrCreateSwapchain");
    for (const bool afterLoss : {false, true}) {
        CAPTURE(afterLoss);
        frames(e, 8);
        CHECK(runtime.calls("xrCreateSwapchain") == made + 5);  // two eyes, the depth of each and the panel
        const std::vector<fa_xr_fake::LayerInfo> sent = layers(runtime);
        REQUIRE(sent.size() == 2);
        CHECK(sent[0].type == openxr::XR_TYPE_COMPOSITION_LAYER_PROJECTION);  // the scene under the panel
        CHECK(sent[1].type == openxr::XR_TYPE_COMPOSITION_LAYER_QUAD);
        fa_xr_fake::DepthInfo left, right;
        CHECK(runtime.depth(0, &left));
        CHECK(runtime.depth(1, &right));
        runtime.act("lossPending", 0);
        frames(e, 6);
        CHECK(runtime.liveHandles() == 0);
        made = runtime.calls("xrCreateSwapchain");  // xr.start makes some of them itself
        call(e, "xr.start");
    }
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr layers: a headset that stopped taking images has the panel back in the eyes, and xr.info says why") {
    PanelGame game;
    const fa_xr_fake::Control& runtime = simulated();
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::D3d11));
    if (!connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(call(e, "xr.info").at("uiLayer").value("drawn", "") == "layer");
    runtime.fail("xrAcquireSwapchainImage", openxr::XR_ERROR_RUNTIME_FAILURE, 0, 1000);
    frames(e, 8);
    const Json info = call(e, "xr.info").at("uiLayer");
    CHECK(info.value("drawn", "") == "eyes");
    CHECK_MESSAGE(info.value("why", "").find("no more images") != std::string::npos, info.dump());
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr layers: Vulkan sends the panel too") {
    PanelGame game;
    const fa_xr_fake::Control& runtime = simulated("XR_KHR_vulkan_enable2");
    Owner owner;
    XR_GAME(e, game, game.config(render::XrApi::Vulkan, "vulkan"));
    if (!vulkan_engine(e) || !connect(e, runtime, owner)) return;
    frames(e, 8);
    CHECK(runtime.calls("xrCreateSwapchain") == 3);  // two eyes and the panel
    CHECK(runtime.calls("quadLayer") > 0);
    CHECK(call(e, "xr.info").at("uiLayer").value("drawn", "") == "layer");
    const std::vector<fa_xr_fake::LayerInfo> sent = layers(runtime);
    REQUIRE(sent.size() == 2);
    CHECK(sent[1].type == openxr::XR_TYPE_COMPOSITION_LAYER_QUAD);
    CHECK(std::string(runtime.violations()) == "");
}

TEST_CASE("xr layers: a bent picture is a cylinder where the runtime has them, its axis in front of it") {
    const Mat4 place = Mat4::translate({0, 1.5f, -2}) * Mat4::scale({1.0f, 0.5f, 1.0f});
    openxr::XrSwapchainSubImage image{};
    openxr::XrCompositionLayerQuad flat{};
    openxr::XrCompositionLayerCylinderKHR bent{};
    const openxr::XrSpace space{};
    CHECK(render::make_quad_layer(space, image, place, 2.0f, false, flat, bent)->type ==
          openxr::XR_TYPE_COMPOSITION_LAYER_QUAD);
    CHECK(flat.size.width == doctest::Approx(2.0f));
    CHECK(flat.size.height == doctest::Approx(1.0f));
    CHECK(flat.pose.position.z == doctest::Approx(-2.0f));
    CHECK(render::make_quad_layer(space, image, place, 0.0f, true, flat, bent)->type ==
          openxr::XR_TYPE_COMPOSITION_LAYER_QUAD);
    CHECK(render::make_quad_layer(space, image, place, 2.0f, true, flat, bent)->type ==
          openxr::XR_TYPE_COMPOSITION_LAYER_CYLINDER_KHR);
    CHECK(bent.radius == doctest::Approx(2.0f));
    CHECK(bent.centralAngle == doctest::Approx(1.0f));  // the arc is as long as the picture is wide
    CHECK(bent.aspectRatio == doctest::Approx(2.0f));
    CHECK(bent.pose.position.y == doctest::Approx(1.5f));
    CHECK(bent.pose.position.z == doctest::Approx(0.0f));
}

#endif  // FA_XR_FAKE_MANIFEST
