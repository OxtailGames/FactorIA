// fa::xr::Session against the simulated runtime: every state, losses, restarts, the frame and its call order. The
// runtime writes down every call the specification does not allow, and each case ends with none and nothing left open.
#include "fa/platform/xr.h"

#include <doctest.h>

#include <chrono>
#include <cmath>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/fs.h"

#if defined(FA_XR_FAKE_MANIFEST)
#include "programs/xr_fake/fake_client.h"
#include "fa/platform/xr_binding.h"
#include "fa/platform/xr_runtime.h"
#include "xr/xr_discovery.h"
#include "fa/platform/xr_swapchain.h"

using namespace fa;
using xr::SessionState;

namespace {

using States = std::vector<SessionState>;

struct Fake {
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    Fake() { runtime.reset(); }
    ~Fake() {
        CHECK(std::string(runtime.violations()) == "");
        CHECK(runtime.liveHandles() == 0);
    }
    xr::SessionOptions options() const {
        xr::SessionOptions o;
        o.runtimeManifest = fa_xr_fake::manifest();
        return o;
    }
    // A session that has been polled once: with the runtime's automatic states, focused.
    void start(xr::Session& session) const { start(session, options()); }
    void start(xr::Session& session, const xr::SessionOptions& o) const {
        const Result<void> started = session.start(o);
        REQUIRE_MESSAGE(started.ok(), (started.ok() ? std::string() : started.error().to_string()));
        session.poll();
    }
};

bool contains(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

bool near(const Vec3& a, const Vec3& b) {
    return std::fabs(a.x - b.x) < 1e-4f && std::fabs(a.y - b.y) < 1e-4f && std::fabs(a.z - b.z) < 1e-4f;
}

// The test's graphics API: one swapchain per eye, cleared and released every frame.
struct FakeBinding final : xr::GraphicsBinding {
    fa_xr_fake::GraphicsBindingFake binding;
    std::vector<xr::Swapchain> swapchains;
    std::vector<openxr::XrViewConfigurationView> sizes;
    std::vector<openxr::XrCompositionLayerProjectionView> views;
    openxr::XrCompositionLayerProjection projection{};
    bool release = true;  // false: a frame whose images were never drawn gives no layer
    bool failCreation = false;
    int ended = 0, layerCalls = 0;
    bool blendAlpha = false;  // of the last frame's layers

    std::string_view extension() const override { return fa_xr_fake::kGraphicsExtension; }
    Result<void> requirements(xr::Runtime& rt, openxr::XrSystemId system) override {
        using Fn = openxr::XrResult(FA_XRAPI_PTR*)(openxr::XrInstance, openxr::XrSystemId);
        const auto ask = reinterpret_cast<Fn>(rt.lookup(fa_xr_fake::kRequirementsFunction));
        if (!ask || !openxr::succeeded(ask(rt.instance, system))) return Error{"no requirements", ""};
        return {};
    }
    const void* session_binding() override { return &binding; }
    Result<void> session_created(xr::Runtime& rt, openxr::XrSession session,
                                 std::span<const openxr::XrViewConfigurationView> eyes) override {
        sizes.assign(eyes.begin(), eyes.end());
        for (const openxr::XrViewConfigurationView& eye : eyes) {
            openxr::XrSwapchainCreateInfo info{};
            info.type = openxr::XR_TYPE_SWAPCHAIN_CREATE_INFO;
            info.usageFlags = openxr::XR_SWAPCHAIN_USAGE_COLOR_ATTACHMENT_BIT;
            info.format = fa_xr_fake::kSwapchainFormat;
            info.sampleCount = info.faceCount = info.arraySize = info.mipCount = 1;
            info.width = eye.recommendedImageRectWidth;
            info.height = eye.recommendedImageRectHeight;
            Result<xr::Swapchain> made = xr::Swapchain::create(rt, session, info);
            if (!made) return made.error();
            Result<u32> count = made->image_count();
            if (!count) return count.error();
            std::vector<fa_xr_fake::SwapchainImageFake> images(*count);
            if (Result<void> r =
                    made->images(reinterpret_cast<openxr::XrSwapchainImageBaseHeader*>(images.data()), *count);
                !r)
                return r;
            CHECK(images.front().image == 100);
            swapchains.push_back(std::move(made).value());
            if (failCreation) return Error{"no memory for the second eye", ""};
        }
        return {};
    }
    void draw() {
        for (xr::Swapchain& swapchain : swapchains) {
            REQUIRE(swapchain.acquire().ok());
            REQUIRE(swapchain.release().ok());
        }
    }
    void layers(const xr::FrameLayers& frame, std::vector<const openxr::XrCompositionLayerBaseHeader*>& out) override {
        ++layerCalls;
        blendAlpha = frame.blendAlpha;
        if (!release) return;
        views.assign(frame.views.size(), openxr::XrCompositionLayerProjectionView{});
        for (std::size_t i = 0; i < views.size(); ++i) {
            views[i].type = openxr::XR_TYPE_COMPOSITION_LAYER_PROJECTION_VIEW;
            views[i].pose = frame.views[i].pose;
            views[i].fov = frame.views[i].fov;
            views[i].subImage.swapchain = swapchains[i].handle();
            views[i].subImage.imageRect.extent = {static_cast<std::int32_t>(sizes[i].recommendedImageRectWidth),
                                                  static_cast<std::int32_t>(sizes[i].recommendedImageRectHeight)};
        }
        projection = {};
        projection.type = openxr::XR_TYPE_COMPOSITION_LAYER_PROJECTION;
        projection.space = frame.space;
        projection.viewCount = static_cast<std::uint32_t>(views.size());
        projection.views = views.data();
        out.push_back(reinterpret_cast<const openxr::XrCompositionLayerBaseHeader*>(&projection));
    }
    void session_ending(xr::Runtime&) override {
        ++ended;
        swapchains.clear();
    }

    // The depth of the surroundings: the runtime's images, each with a number of this test's own to be sampled by.
    bool readsDepth = true, depthHeld = false;
    int depthWidth = 0, depthHeight = 0;
    bool reads_depth() const override { return readsDepth; }
    std::vector<real_depth::NativeImage> depth_images(const EnumerateImages& enumerate, int width,
                                                      int height) override {
        std::uint32_t count = 0;
        REQUIRE(openxr::succeeded(enumerate(0, &count, nullptr)));
        std::vector<fa_xr_fake::SwapchainImageFake> images(count);
        REQUIRE(openxr::succeeded(
            enumerate(count, &count, reinterpret_cast<openxr::XrSwapchainImageBaseHeader*>(images.data()))));
        std::vector<real_depth::NativeImage> out(count);
        for (std::uint32_t i = 0; i < count; ++i) out[i].sample = images[i].image + 1000;
        depthHeld = true;
        depthWidth = width;
        depthHeight = height;
        return out;
    }
    void depth_closing() override { depthHeld = false; }
    // The lock of the queue the runtime may use, and how often the session took it.
    std::mutex queue;
    int queueLocks = 0;
    std::unique_lock<std::mutex> queue_lock() override {
        ++queueLocks;
        return std::unique_lock<std::mutex>(queue);
    }
};

}  // namespace

TEST_CASE("xr session: starting reads the headset and follows the runtime to focused") {
    Fake fake;
    xr::Session session;
    CHECK(session.state() == SessionState::Off);
    CHECK_FALSE(session.begin_frame());
    CHECK(session.poll().changes.empty());

    xr::SessionOptions options = fake.options();
    options.applicationName = "Sable Run";
    REQUIRE(session.start(options).ok());
    CHECK(session.state() == SessionState::Waiting);
    CHECK_FALSE(session.running());
    const xr::PollResult polled = session.poll();
    CHECK(polled.changes == States{SessionState::Waiting, SessionState::Visible, SessionState::Focused});
    CHECK_FALSE(polled.closedByRuntime);
    CHECK_FALSE(polled.recentred);
    CHECK(session.running());
    CHECK(session.state() == SessionState::Focused);

    const xr::Info info = session.info();
    CHECK(info.installed);
    CHECK(info.source == "given");
    CHECK(info.runtimeName == "FactorIA simulated runtime");
    CHECK(info.runtimeVersion == "2.5.1");
    CHECK(info.apiVersion == "1.1");
    CHECK(info.headset);
    CHECK(info.system == "Simulated headset");
    CHECK(info.vendorId == 4242);
    CHECK(info.positionTracking);
    CHECK(info.eyeCount == 2);
    CHECK(info.eyeWidth == 1440);
    CHECK(info.eyeHeight == 1600);
    CHECK(info.maxEyeWidth == 2880);
    CHECK(info.blendModes == std::vector<std::string>{"opaque", "additive"});
    CHECK(info.blendMode == "opaque");
    CHECK(info.spacesKnown);
    CHECK(info.referenceSpaces == std::vector<std::string>{"view", "local", "stage", "localFloor"});
    CHECK(info.originSpace == "localFloor");
    CHECK(info.floorOrigin);
    REQUIRE(info.stageBounds);
    CHECK(info.stageBounds->width == doctest::Approx(3.0f));
    CHECK(info.stageBounds->depth == doctest::Approx(2.5f));
    CHECK(info.state == SessionState::Focused);
    CHECK_FALSE(info.problem);
    CHECK(std::string(fake.runtime.applicationName()) == "Sable Run");

    const Result<void> again = session.start(fake.options());
    REQUIRE_FALSE(again.ok());
    CHECK(contains(again.error().message, "already focused"));
    CHECK(session.state() == SessionState::Focused);
}

TEST_CASE("xr session: the version asked and the floor origin of older runtimes") {
    Fake fake;
    xr::Session session;
    SUBCASE("OpenXR 1.0 with the local floor extension") {
        fake.runtime.set("apiMinor", 0);
        fake.start(session);
        CHECK(session.info().apiVersion == "1.0");
        CHECK(session.info().originSpace == "localFloor");
    }
    SUBCASE("OpenXR 1.0 without it: the stage") {
        fake.runtime.set("apiMinor", 0);
        fake.runtime.extension("XR_EXT_local_floor", 0);
        fake.start(session);
        CHECK(session.info().originSpace == "stage");
        CHECK(session.info().floorOrigin);
    }
    SUBCASE("neither a floor nor a stage: the local space") {
        fake.runtime.set("apiMinor", 0);
        fake.runtime.set("stage", 0);
        fake.runtime.extension("XR_EXT_local_floor", 0);
        fake.start(session);
        CHECK(session.info().originSpace == "local");
        CHECK_FALSE(session.info().floorOrigin);
        CHECK_FALSE(session.info().stageBounds);
    }
    SUBCASE("a runtime that says 1.1 and refuses it") {
        fake.runtime.set("rejectApi11", 1);
        fake.start(session);
        CHECK(session.info().apiVersion == "1.0");
        CHECK(fake.runtime.calls("xrCreateInstance") == 2);
    }
    SUBCASE("the game asks for the local space") {
        xr::SessionOptions options = fake.options();
        options.origin = xr::OriginSpace::Local;
        fake.start(session, options);
        CHECK(session.info().originSpace == "local");
    }
    SUBCASE("the game asks for the stage") {
        xr::SessionOptions options = fake.options();
        options.origin = xr::OriginSpace::Stage;
        fake.start(session, options);
        CHECK(session.info().originSpace == "stage");
    }
    SUBCASE("a runtime without bounds") {
        fake.runtime.bounds(0, 0);
        fake.start(session);
        CHECK_FALSE(session.info().stageBounds);
    }
}

TEST_CASE("xr session: a runtime that cannot be used says why, and nothing stays open") {
    Fake fake;
    xr::Session session;
    const auto refused = [&](const xr::SessionOptions& options, const std::string& part) {
        const Result<void> started = session.start(options);
        REQUIRE_FALSE(started.ok());
        CHECK_MESSAGE(contains(started.error().message, part), started.error().message);
        CHECK(session.state() == SessionState::Error);
        CHECK(session.error().message == started.error().message);
        CHECK(session.info().problem);
        CHECK(session.poll().changes == States{SessionState::Error});
        CHECK_FALSE(session.begin_frame());
        CHECK(fake.runtime.liveHandles() == 0);
    };
    SUBCASE("the negotiation is refused") {
        fake.runtime.set("negotiate", -6);
        refused(fake.options(), "refused");
    }
    SUBCASE("a runtime of OpenXR 2") {
        fake.runtime.set("runtimeApiMajor", 2);
        refused(fake.options(), "OpenXR 2.1.0");
    }
    SUBCASE("another interface version") {
        fake.runtime.set("interfaceVersion", 2);
        refused(fake.options(), "interface version 2");
    }
    SUBCASE("a function is missing") {
        fake.runtime.fail("missing:xrWaitFrame", 0, 0, 1);
        refused(fake.options(), "has no xrWaitFrame");
    }
    SUBCASE("a needed extension is missing") {
        xr::SessionOptions options = fake.options();
        options.requiredExtensions = {"XR_EXT_eye_gaze_interaction"};
        refused(options, "XR_EXT_eye_gaze_interaction");
        CHECK(contains(session.error().message, "FactorIA simulated runtime"));
    }
    SUBCASE("no headless sessions and no graphics") {
        fake.runtime.extension("XR_MND_headless", 0);
        refused(fake.options(), "without a graphics device");
    }
    SUBCASE("the graphics API of the binding is missing") {
        xr::SessionOptions options = fake.options();
        options.graphics = std::make_shared<FakeBinding>();
        refused(options, "XR_FA_fake_graphics");
    }
    SUBCASE("no headset") {
        fake.runtime.set("headset", 0);
        refused(fake.options(), "sees no headset");
    }
    SUBCASE("no stereo view") {
        fake.runtime.set("mono", 1);
        refused(fake.options(), "stereo");
    }
    SUBCASE("no manifest there") {
        xr::SessionOptions options = fake.options();
        options.runtimeManifest = fa_xr_fake::manifest().parent_path() / "none.json";
        refused(options, "none.json");
    }
    // The same session starts once the reason is gone.
    fake.runtime.reset();
    fake.start(session);
    CHECK(session.state() == SessionState::Focused);
    CHECK_FALSE(session.info().problem);
    CHECK(session.error().message.empty());
}

TEST_CASE("xr session: a failure of any call while starting leaves nothing open") {
    Fake fake;
    const std::pair<const char*, int> calls[] = {
        {"xrEnumerateInstanceExtensionProperties", 0},
        {"xrEnumerateInstanceExtensionProperties", 1},
        {"xrCreateInstance", 0},
        {"xrGetInstanceProperties", 0},
        {"xrGetSystem", 0},
        {"xrGetSystemProperties", 0},
        {"xrEnumerateViewConfigurations", 0},
        {"xrEnumerateViewConfigurationViews", 0},
        {"xrEnumerateEnvironmentBlendModes", 0},
        {"xrCreateSession", 0},
        {"xrEnumerateReferenceSpaces", 0},
        {"xrCreateReferenceSpace", 0},
        {"xrCreateReferenceSpace", 1},
    };
    for (const auto& [function, skip] : calls) {
        CAPTURE(function);
        CAPTURE(skip);
        fake.runtime.reset();
        fake.runtime.fail(function, -2 /* XR_ERROR_RUNTIME_FAILURE */, skip, 1);
        xr::Session session;
        const Result<void> started = session.start(fake.options());
        REQUIRE_FALSE(started.ok());
        CHECK(contains(started.error().message, function));
        CHECK(session.state() == SessionState::Error);
        CHECK(fake.runtime.liveHandles() == 0);
        CHECK(std::string(fake.runtime.violations()) == "");
        CHECK(session.start(fake.options()).ok());
    }
}

TEST_CASE("xr runtime: an Android runtime is initialized first and given the program's activity") {
    Fake fake;
    Result<xr::Manifest> manifest = xr::read_manifest(fa_xr_fake::manifest());
    REQUIRE(manifest.ok());
    int vm = 0, activity = 0;  // the runtime only takes the pointers
    xr::RuntimeRequest request;
    request.optional = {openxr::XR_MND_HEADLESS_EXTENSION_NAME};
    request.android = xr::AndroidHost{&vm, &activity};
    const auto offer = [&] {
        fake.runtime.set("loaderInit", 1);
        fake.runtime.extension(openxr::XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME, 1);
        fake.runtime.extension(openxr::XR_KHR_ANDROID_THREAD_SETTINGS_EXTENSION_NAME, 1);
    };
    offer();
    {
        Result<std::unique_ptr<xr::Runtime>> opened = xr::Runtime::open(*manifest, request);
        REQUIRE_MESSAGE(opened.ok(), (opened.ok() ? std::string() : opened.error().to_string()));
        xr::Runtime& rt = **opened;
        CHECK(std::string(fake.runtime.history()).rfind("xrInitializeLoaderKHR\n", 0) == 0);
        CHECK(rt.has(openxr::XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME));

        openxr::XrSystemGetInfo wanted{};
        wanted.type = openxr::XR_TYPE_SYSTEM_GET_INFO;
        wanted.formFactor = openxr::XR_FORM_FACTOR_HEAD_MOUNTED_DISPLAY;
        openxr::XrSystemId system{};
        REQUIRE(openxr::succeeded(rt.api.xrGetSystem(rt.instance, &wanted, &system)));
        openxr::XrSessionCreateInfo create{};
        create.type = openxr::XR_TYPE_SESSION_CREATE_INFO;
        create.systemId = system;
        openxr::XrSession session{};
        REQUIRE(openxr::succeeded(rt.api.xrCreateSession(rt.instance, &create, &session)));
        rt.name_render_thread(session);
        CHECK(fake.runtime.calls("xrSetAndroidApplicationThreadKHR") == 1);
        rt.api.xrDestroySession(session);
    }

    // A manifest that names the function: it is called before the negotiation, by that name.
    fake.runtime.reset();
    fake.runtime.extension(openxr::XR_KHR_ANDROID_CREATE_INSTANCE_EXTENSION_NAME, 1);
    xr::Manifest named = *manifest;
    named.initFunction = "fa_fake_initialize_loader";
    {
        Result<std::unique_ptr<xr::Runtime>> opened = xr::Runtime::open(named, request);
        REQUIRE_MESSAGE(opened.ok(), (opened.ok() ? std::string() : opened.error().to_string()));
        CHECK(fake.runtime.calls("xrInitializeLoaderKHR") == 1);
        CHECK_FALSE((*opened)->has(openxr::XR_KHR_ANDROID_THREAD_SETTINGS_EXTENSION_NAME));
    }
    named.initFunction = "fa_fake_no_such_function";
    CHECK_FALSE(xr::Runtime::open(named, request).ok());

    // Away from Android nothing of this is done.
    fake.runtime.reset();
    offer();
    xr::RuntimeRequest desktop;
    REQUIRE(xr::Runtime::open(*manifest, desktop).ok());
    CHECK(fake.runtime.calls("xrInitializeLoaderKHR") == 0);
}

TEST_CASE("xr runtime: what an Android runtime refuses is said, and a broker's further library is tried") {
    Fake fake;
    Result<xr::Manifest> manifest = xr::read_manifest(fa_xr_fake::manifest());
    REQUIRE(manifest.ok());
    int vm = 0, activity = 0;
    xr::RuntimeRequest request;
    request.android = xr::AndroidHost{&vm, &activity};

    fake.runtime.set("loaderInit", 1);
    fake.runtime.fail("xrInitializeLoaderKHR", -2 /* XR_ERROR_RUNTIME_FAILURE */, 0, 1);
    Result<std::unique_ptr<xr::Runtime>> failed = xr::Runtime::open(*manifest, request);
    REQUIRE_FALSE(failed.ok());
    CHECK(contains(failed.error().message, "xrInitializeLoaderKHR failed"));
    CHECK(contains(failed.error().message, "XR_ERROR_RUNTIME_FAILURE"));

    fake.runtime.set("negotiate", -6 /* XR_ERROR_INITIALIZATION_FAILED */);
    failed = xr::Runtime::open(*manifest, request);
    REQUIRE_FALSE(failed.ok());
    CHECK(contains(failed.error().message, "without the OpenXR loader"));
    CHECK(contains(failed.error().hint, "factoria feedback"));
    fake.runtime.set("negotiate", 0);

    xr::Manifest broker = *manifest;
    broker.library = manifest->library.parent_path() / "not_there.so";
    CHECK_FALSE(xr::Runtime::open(broker, request).ok());
    broker.others = {*manifest};
    Result<std::unique_ptr<xr::Runtime>> opened = xr::Runtime::open(broker, request);
    CHECK_MESSAGE(opened.ok(), (opened.ok() ? std::string() : opened.error().to_string()));
}

TEST_CASE("xr session: every state the runtime sends") {
    Fake fake;
    fake.runtime.set("auto", 0);
    xr::Session session;
    fake.start(session);
    const auto send = [&](openxr::XrSessionState state) {
        fake.runtime.act("state", state);
        return session.poll().changes;
    };
    CHECK(send(openxr::XR_SESSION_STATE_IDLE).empty());
    CHECK(send(openxr::XR_SESSION_STATE_READY).empty());
    CHECK(session.running());
    CHECK(fake.runtime.calls("xrBeginSession") == 1);
    CHECK(send(openxr::XR_SESSION_STATE_SYNCHRONIZED).empty());
    CHECK(send(openxr::XR_SESSION_STATE_VISIBLE) == States{SessionState::Visible});
    CHECK(send(openxr::XR_SESSION_STATE_FOCUSED) == States{SessionState::Focused});
    CHECK(send(openxr::XR_SESSION_STATE_VISIBLE) == States{SessionState::Visible});  // the headset's menu is open
    CHECK(send(openxr::XR_SESSION_STATE_SYNCHRONIZED) == States{SessionState::Waiting});
    CHECK(send(openxr::XR_SESSION_STATE_STOPPING) == States{SessionState::Stopping});
    CHECK_FALSE(session.running());
    CHECK(fake.runtime.calls("xrEndSession") == 1);
    CHECK_FALSE(session.begin_frame());
    CHECK(send(openxr::XR_SESSION_STATE_IDLE) == States{SessionState::Waiting});
    CHECK(send(openxr::XR_SESSION_STATE_READY).empty());  // awake again
    CHECK(session.running());
    CHECK(fake.runtime.calls("xrBeginSession") == 2);
}

TEST_CASE("xr session: a headset put to sleep and back") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    fake.runtime.act("sleep", 0);
    const xr::PollResult slept = session.poll();
    CHECK(slept.changes == States{SessionState::Waiting, SessionState::Stopping, SessionState::Waiting});
    CHECK_FALSE(slept.closedByRuntime);
    CHECK_FALSE(session.running());
    CHECK_FALSE(session.begin_frame());
    fake.runtime.act("wake", 0);
    CHECK(session.poll().changes == States{SessionState::Visible, SessionState::Focused});
    CHECK(session.begin_frame());
}

TEST_CASE("xr session: stopping, closing and the user quitting from the headset") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    SUBCASE("the game stops it") {
        session.stop();
        CHECK(session.state() == SessionState::Stopping);
        session.stop();
        const xr::PollResult polled = session.poll();
        CHECK(polled.changes == States{SessionState::Stopping, SessionState::Off});
        CHECK_FALSE(polled.closedByRuntime);
        CHECK(fake.runtime.calls("xrRequestExitSession") == 1);
        CHECK(fake.runtime.calls("xrEndSession") == 1);
    }
    SUBCASE("the game closes it at once") {
        session.close();
        CHECK(session.state() == SessionState::Off);
        CHECK(fake.runtime.calls("xrDestroyInstance") == 1);
    }
    SUBCASE("the runtime refuses to be asked") {
        fake.runtime.fail("xrRequestExitSession", -2, 0, 1);
        session.stop();
        CHECK(session.state() == SessionState::Off);
    }
    SUBCASE("the user quits from the headset's menu") {
        fake.runtime.act("quit", 0);
        const xr::PollResult polled = session.poll();
        CHECK(polled.closedByRuntime);
        CHECK(polled.changes ==
              States{SessionState::Waiting, SessionState::Stopping, SessionState::Waiting, SessionState::Off});
        CHECK_FALSE(session.poll().closedByRuntime);
    }
    CHECK(session.state() == SessionState::Off);
    CHECK(session.error().message.empty());
    CHECK(fake.runtime.liveHandles() == 0);
    session.close();
    session.stop();
    fake.start(session);
    CHECK(session.state() == SessionState::Focused);
}

TEST_CASE("xr session: stopping before the runtime was ready") {
    Fake fake;
    xr::Session session;
    REQUIRE(session.start(fake.options()).ok());
    session.stop();
    CHECK(session.state() == SessionState::Off);
    CHECK(fake.runtime.calls("xrBeginSession") == 0);
}

TEST_CASE("xr session: the session or the runtime is lost, and another starts") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    SUBCASE("the runtime says it will lose the session") { fake.runtime.act("lossPending", 0); }
    SUBCASE("the runtime is going away") { fake.runtime.act("instanceLoss", 0); }
    SUBCASE("polling finds it gone") { fake.runtime.fail("xrPollEvent", -51, 0, 1); }
    const xr::PollResult polled = session.poll();
    CHECK(polled.changes == States{SessionState::Lost});
    CHECK(session.state() == SessionState::Lost);
    CHECK_FALSE(session.running());
    CHECK(contains(session.error().message, "FactorIA simulated runtime"));
    CHECK(contains(session.error().hint, "Session::start"));
    CHECK(session.info().problem);
    CHECK_FALSE(session.begin_frame());
    CHECK(fake.runtime.liveHandles() == 0);
    fake.start(session);
    CHECK(session.state() == SessionState::Focused);
    CHECK(session.begin_frame());
}

TEST_CASE("xr session: one live session per program, and what is installed while it runs") {
    Fake fake;
    xr::Session first, second;
    fake.start(first);
    const Result<void> refused = second.start(fake.options());
    REQUIRE_FALSE(refused.ok());
    CHECK(contains(refused.error().message, "already running"));
    CHECK(second.state() == SessionState::Error);
    CHECK(first.state() == SessionState::Focused);

    const xr::Info live = xr::probe(fa_xr_fake::manifest());
    CHECK(live.state == SessionState::Focused);
    CHECK(live.system == "Simulated headset");
    CHECK(fake.runtime.calls("xrCreateInstance") == 1);

    xr::Session moved = std::move(first);
    CHECK(moved.state() == SessionState::Focused);
    moved.close();
    CHECK(second.start(fake.options()).ok());
}

TEST_CASE("xr session: thirty frames of a moving head, in the engine's axes") {
    Fake fake;
    const float position[3] = {1.0f, 1.6f, -2.0f};
    const float perFrame[3] = {0.0f, 0.0f, -0.1f};
    fake.runtime.head(position, 90.0f, perFrame, 0.0f);
    xr::Session session;
    fake.start(session);
    i64 before = 0;
    for (int i = 0; i < 30; ++i) {
        xr::Frame frame = session.begin_frame();
        REQUIRE(frame);
        const xr::FrameData& data = frame.data();
        CHECK(data.displayPeriod == 11'111'111);
        CHECK(data.displayTime > before);
        before = data.displayTime;
        CHECK_FALSE(data.shouldRender);  // headless
        CHECK(data.head.tracked);
        CHECK(near(data.head.position, {1.0f, 1.6f, -2.0f - 0.1f * static_cast<float>(i)}));
        // Turned 90 degrees to the left around +Y: forward (-Z) points to -X, and the right eye's side (+X) to -Z.
        CHECK(near(data.head.orientation.rotate({0, 0, -1}), {-1, 0, 0}));
        REQUIRE(data.eyeCount == 2);
        CHECK(near(data.eyes[1].pose.position - data.eyes[0].pose.position, {0, 0, -0.064f}));
        CHECK(data.eyes[0].fov.left == doctest::Approx(-0.9f));
        CHECK(data.eyes[1].fov.right == doctest::Approx(0.9f));
        CHECK(data.eyes[0].fov.up > 0);
        CHECK(data.eyes[0].fov.down < 0);
        CHECK(frame.end().ok());
        CHECK_FALSE(frame);
        CHECK(frame.end().ok());
    }
    CHECK(fake.runtime.calls("xrWaitFrame") == 30);
    CHECK(fake.runtime.calls("xrEndFrame") == 30);
    CHECK(fake.runtime.calls("layer") == 0);
}

TEST_CASE("xr session: poses the runtime has not located are marked") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    SUBCASE("valid but not tracked") {
        fake.runtime.set("tracked", 0);
        xr::Frame frame = session.begin_frame();
        CHECK(frame.data().head.positionValid);
        CHECK_FALSE(frame.data().head.tracked);
    }
    SUBCASE("numbers that are not numbers") {
        fake.runtime.set("badPose", 1);
        xr::Frame frame = session.begin_frame();
        CHECK_FALSE(frame.data().head.positionValid);
        CHECK_FALSE(frame.data().head.orientationValid);
        CHECK(near(frame.data().head.position, {0, 0, 0}));
        CHECK(frame.data().head.orientation.w == doctest::Approx(1.0f));
    }
}

TEST_CASE("xr session: a frame that was begun is always ended") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    {
        xr::Frame dropped = session.begin_frame();
    }
    CHECK(fake.runtime.calls("xrEndFrame") == 1);

    xr::Frame held = session.begin_frame();
    REQUIRE(held);
    CHECK_FALSE(session.begin_frame());  // one at a time
    CHECK(fake.runtime.calls("xrWaitFrame") == 2);
    xr::Frame moved = std::move(held);
    CHECK_FALSE(held);  // NOLINT(bugprone-use-after-move): a moved frame is empty
    CHECK(moved.end().ok());
    CHECK(fake.runtime.calls("xrEndFrame") == 2);
    moved = session.begin_frame();
    REQUIRE(moved);

    SUBCASE("replaced by another") {
        moved = xr::Frame();
        CHECK(fake.runtime.calls("xrEndFrame") == 3);
    }
    SUBCASE("the session is closed first") {
        session.close();
        CHECK(fake.runtime.calls("xrEndFrame") == 3);
        CHECK(moved.end().ok());
        CHECK(fake.runtime.calls("xrEndFrame") == 3);
    }
    SUBCASE("the session is destroyed first") {
        session = xr::Session();
        CHECK(fake.runtime.calls("xrEndFrame") == 3);
        CHECK(moved.end().ok());
    }
    SUBCASE("the runtime stops the session in the middle of it") {
        fake.runtime.act("sleep", 0);
        session.poll();
        CHECK(fake.runtime.calls("xrEndFrame") == 3);
        const std::string history = fake.runtime.history();
        CHECK(history.rfind("xrEndFrame") < history.rfind("xrEndSession"));
        CHECK(moved.end().ok());
    }
    SUBCASE("the session is lost in the middle of it") {
        fake.runtime.act("lossPending", 0);
        session.poll();
        CHECK(session.state() == SessionState::Lost);
        CHECK(moved.end().ok());
        CHECK(fake.runtime.calls("xrEndFrame") == 2);  // nothing to end in a lost session
    }
}

TEST_CASE("xr session: a failure inside a frame") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    const auto fails = [&](const char* function, int result, SessionState state) {
        fake.runtime.fail(function, result, 0, 1);
        CHECK_FALSE(session.begin_frame());
        CHECK(session.state() == state);
        CHECK(contains(session.error().message, function));
        CHECK(fake.runtime.liveHandles() == 0);
    };
    SUBCASE("waiting finds the runtime gone") { fails("xrWaitFrame", -13, SessionState::Lost); }
    SUBCASE("waiting fails") { fails("xrWaitFrame", -2, SessionState::Error); }
    SUBCASE("beginning finds the session lost") { fails("xrBeginFrame", -17, SessionState::Lost); }
    SUBCASE("locating the eyes finds the session lost") { fails("xrLocateViews", -17, SessionState::Lost); }
    SUBCASE("locating the head finds the session lost") { fails("xrLocateSpace", -17, SessionState::Lost); }
    SUBCASE("ending finds the session lost") {
        xr::Frame frame = session.begin_frame();
        fake.runtime.fail("xrEndFrame", -17, 0, 1);
        const Result<void> ended = frame.end();
        REQUIRE_FALSE(ended.ok());
        CHECK(contains(ended.error().message, "XR_ERROR_SESSION_LOST"));
        CHECK(session.state() == SessionState::Lost);
    }
    SUBCASE("eyes that cannot be located once") {
        fake.runtime.fail("xrLocateViews", -30, 0, 1);
        xr::Frame frame = session.begin_frame();
        REQUIRE(frame);
        CHECK(frame.data().eyeCount == 0);
        CHECK(frame.end().ok());
        CHECK(session.state() == SessionState::Focused);
    }
}

TEST_CASE("xr session: a failure while the runtime changes its state") {
    Fake fake;
    xr::Session session;
    SUBCASE("beginning") {
        fake.runtime.fail("xrBeginSession", -2, 0, 1);
        fake.start(session);
        CHECK(session.state() == SessionState::Error);
        CHECK(contains(session.error().message, "xrBeginSession"));
    }
    SUBCASE("ending") {
        fake.start(session);
        fake.runtime.fail("xrEndSession", -2, 0, 1);
        fake.runtime.act("sleep", 0);
        session.poll();
        CHECK(session.state() == SessionState::Error);
        CHECK(contains(session.error().message, "xrEndSession"));
    }
    CHECK(fake.runtime.liveHandles() == 0);
}

TEST_CASE("xr session: recentring reads the bounds again") {
    Fake fake;
    xr::Session session;
    fake.start(session);
    fake.runtime.bounds(4.0f, 1.0f);
    fake.runtime.act("recentre", 0);
    const xr::PollResult polled = session.poll();
    CHECK(polled.recentred);
    CHECK(polled.changes.empty());
    REQUIRE(session.info().stageBounds);
    CHECK(session.info().stageBounds->width == doctest::Approx(4.0f));
    CHECK(xr::probe().stageBounds->depth == doctest::Approx(1.0f));
    CHECK_FALSE(session.poll().recentred);
}

TEST_CASE("xr session: a graphics binding draws into swapchains and its layers reach the runtime") {
    Fake fake;
    fake.runtime.extension(fa_xr_fake::kGraphicsExtension, 1);
    auto binding = std::make_shared<FakeBinding>();
    xr::SessionOptions options = fake.options();
    options.graphics = binding;
    xr::Session session;

    SUBCASE("frames") {
        fake.start(session, options);
        CHECK(fake.runtime.calls(fa_xr_fake::kRequirementsFunction) == 1);
        CHECK(binding->swapchains.size() == 2);
        for (int i = 0; i < 4; ++i) {
            xr::Frame frame = session.begin_frame();
            REQUIRE(frame);
            CHECK(frame.data().shouldRender);
            binding->draw();
            CHECK(frame.end().ok());
        }
        CHECK(binding->layerCalls == 4);
        CHECK(fake.runtime.calls("projectionLayer") == 4);
        // A frame nobody drew is ended without layers.
        binding->release = false;
        CHECK(session.begin_frame().end().ok());
        CHECK(fake.runtime.calls("projectionLayer") == 4);
        session.close();
        CHECK(binding->ended == 1);
    }
    SUBCASE("a binding that fails half way") {
        binding->failCreation = true;
        const Result<void> started = session.start(options);
        REQUIRE_FALSE(started.ok());
        CHECK(started.error().message == "no memory for the second eye");
        CHECK(binding->ended == 1);
    }
    SUBCASE("the session is lost") {
        fake.start(session, options);
        fake.runtime.act("lossPending", 0);
        session.poll();
        CHECK(binding->ended == 1);
        CHECK(binding->swapchains.empty());
    }
}

TEST_CASE("xr probe: what is installed, closed again before it returns") {
    Fake fake;
    SUBCASE("a headset") {
        const xr::Info info = xr::probe(fa_xr_fake::manifest());
        CHECK(info.installed);
        CHECK(info.runtimeName == "FactorIA simulated runtime");
        CHECK(info.extensions ==
              std::vector<std::string>{"XR_EXT_hand_tracking", "XR_EXT_local_floor", "XR_MND_headless"});
        CHECK(info.system == "Simulated headset");
        CHECK(info.spacesKnown);
        CHECK(info.referenceSpaces.size() == 4);
        CHECK(info.stageBounds);
        CHECK(info.originSpace.empty());
        CHECK(info.state == SessionState::Off);
        CHECK_FALSE(info.problem);
    }
    SUBCASE("without headless sessions the spaces are unknown") {
        fake.runtime.extension("XR_MND_headless", 0);
        const xr::Info info = xr::probe(fa_xr_fake::manifest());
        CHECK(info.headset);
        CHECK_FALSE(info.spacesKnown);
        CHECK(fake.runtime.calls("xrCreateSession") == 0);
        CHECK_FALSE(info.problem);
    }
    SUBCASE("no headset") {
        fake.runtime.set("headset", 0);
        const xr::Info info = xr::probe(fa_xr_fake::manifest());
        CHECK(info.installed);
        CHECK_FALSE(info.headset);
        REQUIRE(info.problem);
        CHECK(contains(info.problem->message, "sees no headset"));
    }
    SUBCASE("a session that cannot be made") {
        fake.runtime.fail("xrCreateSession", -2, 0, 1);
        const xr::Info info = xr::probe(fa_xr_fake::manifest());
        REQUIRE(info.problem);
    }
    SUBCASE("the default manifest") {
        xr::set_default_runtime_manifest(fa_xr_fake::manifest());
        CHECK(xr::probe().runtimeName == "FactorIA simulated runtime");
        xr::Session session;
        CHECK(session.start().ok());
        session.close();
        xr::set_default_runtime_manifest({});
    }
    CHECK(fake.runtime.calls("xrCreateInstance") == fake.runtime.calls("xrDestroyInstance"));
}
#endif  // FA_XR_FAKE_MANIFEST

TEST_CASE("xr session: names of the states") {
    CHECK(std::string(xr::to_string(xr::SessionState::Off)) == "off");
    CHECK(std::string(xr::to_string(xr::SessionState::Lost)) == "lost");
}

TEST_CASE("xr session: how far the real surroundings are, where the headset measures it") {
    Fake fake;
    fake.runtime.extension("XR_META_environment_depth", 1);
    fake.runtime.extension(fa_xr_fake::kGraphicsExtension, 1);
    const auto binding = std::make_shared<FakeBinding>();
    xr::SessionOptions options = fake.options();
    options.graphics = binding;
    options.depth = true;
    xr::Session session;
    // Frames asking for the depth (or not); the picture of the last one.
    const auto frames = [&](bool wanted, bool hands = true, int count = 2) {
        real_depth::Frame last;
        for (int i = 0; i < count; ++i) {
            session.set_depth_wanted(wanted, hands);
            session.poll();
            xr::Frame frame = session.begin_frame();
            binding->draw();
            last = frame.data().depth;
            CHECK(frame.end().ok());
        }
        return last;
    };
    SUBCASE("nothing is made before a game wants it, then a picture each frame, and it stops with the game") {
        fake.start(session, options);
        CHECK(session.info().environmentDepth);
        CHECK(session.info().environmentDepthWithoutHands);
        CHECK_FALSE(frames(false).picture);
        CHECK(fake.runtime.calls("xrCreateEnvironmentDepthProviderMETA") == 0);
        const real_depth::Frame one = frames(true);
        REQUIRE(one.picture);
        CHECK(fake.runtime.calls("xrCreateEnvironmentDepthProviderMETA") == 1);
        CHECK(binding->depthWidth == 64);
        CHECK(binding->depthHeight == 64);
        CHECK(one.picture->width == 64);
        CHECK(one.picture->meters.empty());
        CHECK(one.picture->image.sample >= 1200);
        CHECK(one.picture->nearZ == doctest::Approx(0.1f));
        CHECK(one.picture->farZ == 0.0f);  // the runtime's +infinity: a shader cannot do sums with that
        CHECK(one.views[1].pose.position.x == doctest::Approx(0.03f));
        CHECK(one.views[1].right == doctest::Approx(1.0f));
        CHECK(one.views[1].down == doctest::Approx(-0.8f));
        const real_depth::Frame two = frames(true, true, 1);
        REQUIRE(two.picture);
        CHECK(two.picture->serial > one.picture->serial);
        CHECK(two.picture->image.sample != one.picture->image.sample);  // the runtime's next image
        const int acquired = fake.runtime.calls("xrAcquireEnvironmentDepthImageMETA");
        CHECK_FALSE(frames(false).picture);
        CHECK(fake.runtime.calls("xrStopEnvironmentDepthProviderMETA") == 1);
        CHECK(fake.runtime.calls("xrAcquireEnvironmentDepthImageMETA") == acquired);
        CHECK(frames(true).picture);
        CHECK(fake.runtime.calls("xrStartEnvironmentDepthProviderMETA") == 2);
        CHECK(fake.runtime.calls("xrCreateEnvironmentDepthProviderMETA") == 1);
        CHECK(fake.runtime.calls("xrSetEnvironmentDepthHandRemovalMETA") == 0);
        session.close();
        CHECK_FALSE(binding->depthHeld);
        const std::string history = fake.runtime.history();
        CHECK(history.find("depth images destroyed\n") < history.find("depth provider destroyed\n"));
    }
    SUBCASE("an image is acquired under the queue's lock, as the eyes' are") {
        fake.start(session, options);
        frames(true);
        int before = binding->queueLocks;
        frames(false, true, 1);
        const int without = binding->queueLocks - before;
        before = binding->queueLocks;
        CHECK(frames(true, true, 1).picture);
        CHECK(binding->queueLocks - before == without + 1);
    }
    SUBCASE("views no picture can be looked up in give none") {
        fake.runtime.set("depthNoWidth", 1);
        fake.start(session, options);
        CHECK_FALSE(frames(true).picture);
        fake.runtime.set("depthNoWidth", 0);
        CHECK(frames(true).picture);
    }
    SUBCASE("the hands are left out on request, where the headset can") {
        fake.start(session, options);
        frames(true, false);
        frames(true, false);
        CHECK(fake.runtime.calls("xrSetEnvironmentDepthHandRemovalMETA") == 1);
        CHECK(std::string(fake.runtime.history()).find("depth leaves the hands out\n") != std::string::npos);
        frames(true, true);
        CHECK(std::string(fake.runtime.history()).find("depth keeps the hands\n") != std::string::npos);
        session.close();
        fake.runtime.set("depthHands", 0);
        fake.start(session, options);
        CHECK(session.info().environmentDepth);
        CHECK_FALSE(session.info().environmentDepthWithoutHands);
        CHECK(frames(true, false).picture);
        CHECK(fake.runtime.calls("xrSetEnvironmentDepthHandRemovalMETA") == 2);
    }
    SUBCASE("nothing to hand out yet is no failure") {
        fake.runtime.set("depthNotAvailable", 1);
        fake.start(session, options);
        CHECK_FALSE(frames(true).picture);
        fake.runtime.set("depthNotAvailable", 0);
        CHECK(frames(true).picture);
    }
    SUBCASE("a runtime that refuses turns it off, and the frames go on") {
        fake.start(session, options);
        REQUIRE(frames(true).picture);
        fake.runtime.fail("xrAcquireEnvironmentDepthImageMETA", openxr::XR_ERROR_RUNTIME_FAILURE, 0, 1);
        CHECK_FALSE(frames(true, true, 1).picture);
        CHECK_FALSE(binding->depthHeld);
        CHECK_FALSE(session.info().environmentDepth);  // and no longer offered
        CHECK_FALSE(session.info().environmentDepthWithoutHands);
        CHECK_FALSE(frames(true).picture);
        CHECK(fake.runtime.calls("xrCreateEnvironmentDepthProviderMETA") == 1);
        CHECK(session.state() == SessionState::Focused);
    }
    SUBCASE("a headset that does not measure, or a graphics API that cannot read it, says so") {
        SUBCASE("the headset") { fake.runtime.set("depth", 0); }
        SUBCASE("the graphics API") { binding->readsDepth = false; }
        fake.start(session, options);
        CHECK_FALSE(session.info().environmentDepth);
        CHECK_FALSE(frames(true).picture);
        CHECK(fake.runtime.calls("xrCreateEnvironmentDepthProviderMETA") == 0);
    }
    SUBCASE("a project that does not ask for it does not get the extension") {
        options.depth = false;
        fake.start(session, options);
        CHECK_FALSE(session.info().environmentDepth);
        CHECK_FALSE(frames(true).picture);
        CHECK(fake.runtime.calls("xrCreateEnvironmentDepthProviderMETA") == 0);
    }
}

TEST_CASE("xr session: showing the real world by a blend mode, else by the passthrough layer") {
    Fake fake;
    xr::SessionOptions options = fake.options();
    xr::Session session;
    std::shared_ptr<FakeBinding> binding;  // with one, the frames have images, as a game that draws
    const auto frames = [&](bool see) {
        session.set_passthrough(see);
        for (int i = 0; i < 2; ++i) {
            xr::Frame frame = session.begin_frame();
            REQUIRE(frame);
            if (binding) binding->draw();
            REQUIRE(frame.end().ok());
        }
    };
    SUBCASE("a headset with alpha blending takes it, only for the frames that show the room") {
        fake.runtime.set("alpha", 1);
        fake.runtime.extension(fa_xr_fake::kGraphicsExtension, 1);
        binding = std::make_shared<FakeBinding>();
        options.graphics = binding;
        REQUIRE(session.start(options).ok());
        session.poll();
        CHECK(session.info().passthrough == "alphaBlend");
        for (const bool see : {false, true}) {
            session.set_passthrough(see);
            xr::Frame frame = session.begin_frame();
            REQUIRE(frame);
            binding->draw();
            REQUIRE(frame.end().ok());
            CHECK(binding->blendAlpha == see);
            CHECK(fake.runtime.calls("seeThroughFrame3") == (see ? 1 : 0));
        }
        session.close();
    }
    SUBCASE("a headset of clear glasses adds") {
        fake.runtime.set("additive", 1);
        REQUIRE(session.start(options).ok());
        session.poll();
        CHECK(session.info().passthrough == "additive");
    }
    SUBCASE("without one, the layer of XR_FB_passthrough goes under the game's while it is asked for") {
        fake.runtime.extension("XR_FB_passthrough", 1);
        fake.runtime.extension(fa_xr_fake::kGraphicsExtension, 1);
        binding = std::make_shared<FakeBinding>();
        options.graphics = binding;
        REQUIRE(session.start(options).ok());
        session.poll();
        CHECK(session.info().passthrough == "layer");
        frames(false);
        CHECK(fake.runtime.calls("xrCreatePassthroughFB") == 0);
        frames(true);
        CHECK(fake.runtime.calls("xrCreatePassthroughFB") == 1);
        CHECK(fake.runtime.calls("passthroughUnder") == 2);
        frames(false);
        CHECK(fake.runtime.calls("xrPassthroughPauseFB") == 1);
        session.close();
        CHECK(std::string(fake.runtime.history()).find("passthrough destroyed\n") != std::string::npos);
    }
    SUBCASE("the extension in a headset with no cameras to show is not a way to see through") {
        fake.runtime.set("passthroughCameras", 0);
        fake.runtime.extension("XR_FB_passthrough", 1);
        REQUIRE(session.start(options).ok());
        session.poll();
        CHECK(session.info().passthrough.empty());
        frames(true);
        CHECK(fake.runtime.calls("xrCreatePassthroughFB") == 0);
        CHECK(fake.runtime.calls("passthroughUnder") == 0);
    }
    SUBCASE("a headset that cannot see through says so, and nothing changes") {
        REQUIRE(session.start(options).ok());
        session.poll();
        CHECK(session.info().passthrough.empty());
        frames(true);
        CHECK(fake.runtime.calls("passthroughUnder") == 0);
    }
}

TEST_CASE("xr session: anchors as XR_FB_spatial_entity keeps them") {
    Fake fake;
    fake.runtime.extension("XR_FB_spatial_entity", 1);
    fake.runtime.extension("XR_FB_spatial_entity_storage", 1);
    fake.runtime.extension("XR_FB_spatial_entity_query", 1);
    xr::SessionOptions options = fake.options();
    options.anchors = true;
    xr::Session session;
    const auto frames = [&](int count) {
        for (int i = 0; i < count; ++i) {
            session.poll();
            xr::Frame frame = session.begin_frame();
            REQUIRE(frame);
            REQUIRE(frame.end().ok());
        }
    };
    using Kind = anchors::Request::Kind;
    using State = anchors::State;
    const auto ask = [&](Kind kind, const char* name, const std::string& id = {}) {
        anchors::Request r;
        r.kind = kind;
        r.name = name;
        r.position = {0.25f, 1.0f, -0.5f};
        r.id = id;
        return session.anchor_request(r);
    };
    const auto of = [&](const char* name) {
        const anchors::SetPtr set = session.anchors();
        const anchors::Anchor* a = set ? set->find(name) : nullptr;
        REQUIRE(a);
        return *a;
    };

    SUBCASE("made, saved, found by its id in another session, and removed") {
        fake.start(session, options);
        frames(1);
        CHECK(!session.anchors());  // nothing was asked of the headset
        CHECK(fake.runtime.calls("xrCreateSpatialAnchorFB") == 0);
        REQUIRE(ask(Kind::Create, "door"));
        frames(3);
        CHECK(of("door").state == State::Tracked);
        CHECK(near(of("door").position, {0.25f, 1.0f, -0.5f}));
        CHECK(of("door").saved.empty());
        REQUIRE(ask(Kind::Save, "door"));
        frames(4);
        const std::string id = of("door").saved;
        CHECK(id.size() == 32);
        CHECK(of("door").error.empty());
        fake.runtime.set("anchorShift", 10);  // the tracking corrected itself
        frames(1);
        CHECK(near(of("door").position, {0.35f, 1.0f, -0.5f}));
        fake.runtime.set("anchorsUnseen", 1);
        frames(1);
        CHECK(of("door").state == State::Lost);
        CHECK(near(of("door").position, {0.35f, 1.0f, -0.5f}));  // where it was last seen
        fake.runtime.set("anchorsUnseen", 0);
        fake.runtime.set("anchorShift", 0);
        session.close();

        fake.start(session, options);
        frames(1);
        CHECK(!session.anchors());
        REQUIRE(ask(Kind::Load, "door", id));
        frames(4);
        CHECK(of("door").state == State::Tracked);
        CHECK(of("door").saved == id);
        CHECK(near(of("door").position, {0.25f, 1.0f, -0.5f}));
        REQUIRE(ask(Kind::Remove, "door", id));
        frames(4);
        CHECK(session.anchors()->anchors.empty());
        CHECK(fake.runtime.calls("xrEraseSpaceFB") == 1);
        REQUIRE(ask(Kind::Load, "door", id));
        frames(4);
        CHECK(of("door").state == State::NotFound);
        session.close();
    }
    SUBCASE("an anchor that is not loaded is erased through a query, and a bad id is not found") {
        fake.start(session, options);
        frames(1);
        REQUIRE(ask(Kind::Create, "door"));
        frames(3);
        REQUIRE(ask(Kind::Save, "door"));
        frames(4);
        const std::string id = of("door").saved;
        session.close();
        fake.start(session, options);
        frames(1);
        REQUIRE(ask(Kind::Remove, "door", id));
        frames(4);
        CHECK(fake.runtime.calls("xrEraseSpaceFB") == 1);
        REQUIRE(ask(Kind::Load, "door", "not an id"));
        frames(2);
        CHECK(of("door").state == State::NotFound);
        session.close();
    }
    SUBCASE("every request is answered, with the events the simulated headset gives") {
        fake.start(session, options);
        frames(1);
        anchors::SetPtr last;
        const auto after = [&](Kind kind, const char* name, const std::string& id = {}) {
            REQUIRE(ask(kind, name, id));
            frames(4);
            constexpr const char* kKinds[] = {"found", "lost", "saved", "notFound", "failed", "removed"};
            std::string out;
            for (const anchors::Change& c : anchors::changes(last, session.anchors())) {
                if (!out.empty()) out += ", ";
                out += std::string(kKinds[static_cast<std::size_t>(c.kind)]) + " " + c.name;
            }
            last = session.anchors();
            return out;
        };
        CHECK(after(Kind::Create, "door") == "found door");
        CHECK(after(Kind::Create, "door") == "found door");
        CHECK(after(Kind::Save, "door") == "saved door");
        CHECK(after(Kind::Save, "door") == "saved door");
        const std::string id = of("door").saved;
        CHECK(after(Kind::Load, "door", id) == "found door");
        CHECK(after(Kind::Load, "lamp", std::string(32, '0')) == "notFound lamp");
        CHECK(after(Kind::Load, "lamp", std::string(32, '0')) == "notFound lamp");
        CHECK(after(Kind::Save, "lamp") == "failed lamp");
        CHECK(after(Kind::Save, "lamp") == "failed lamp");
        CHECK(after(Kind::Remove, "nothing") == "removed nothing");
        CHECK(after(Kind::Remove, "nothing") == "removed nothing");
        CHECK(after(Kind::Remove, "lamp") == "removed lamp");
        for (std::size_t i = 1; i < anchors::kMaxAnchors; ++i) REQUIRE(ask(Kind::Create, std::to_string(i).c_str()));
        frames(3);
        last = session.anchors();
        REQUIRE(last->anchors.size() == anchors::kMaxAnchors);
        CHECK(after(Kind::Create, "more") == "failed more");
        CHECK(contains(last->replies.back().error, "already 64 anchors"));
        CHECK(after(Kind::Load, "more", id) == "failed more");
        CHECK(after(Kind::Save, "more") == "failed more");
        CHECK(last->anchors.size() == anchors::kMaxAnchors);
        session.close();
    }
    SUBCASE("a saved anchor loaded in this session is erased once it is storable") {
        fake.start(session, options);
        frames(1);
        REQUIRE(ask(Kind::Create, "door"));
        frames(3);
        REQUIRE(ask(Kind::Save, "door"));
        frames(4);
        const std::string id = of("door").saved;
        session.close();
        fake.start(session, options);
        frames(1);
        REQUIRE(ask(Kind::Load, "door", id));
        frames(4);
        REQUIRE(of("door").state == State::Tracked);
        REQUIRE(ask(Kind::Remove, "door", id));
        frames(4);
        CHECK(fake.runtime.calls("xrEraseSpaceFB") == 1);
        REQUIRE(ask(Kind::Load, "door", id));
        frames(4);
        CHECK(of("door").state == State::NotFound);
        session.close();
    }
    SUBCASE("a query the headset fails is a failure, not an anchor that is not there") {
        fake.start(session, options);
        frames(1);
        fake.runtime.set("anchorQueryFails", 1);
        REQUIRE(ask(Kind::Load, "door", std::string(32, '0')));
        frames(4);
        CHECK(of("door").state == State::Failed);
        CHECK(contains(of("door").error, "xrQuerySpacesFB"));
        session.close();
    }
    SUBCASE("a runtime that refuses says so on the anchor") {
        fake.start(session, options);
        frames(1);
        REQUIRE(ask(Kind::Save, "door"));
        frames(1);
        CHECK(of("door").state == State::Failed);
        CHECK(contains(of("door").error, "only a tracked anchor"));
        fake.runtime.set("anchorRefused", 1);
        REQUIRE(ask(Kind::Create, "door"));
        frames(3);
        CHECK(of("door").state == State::Failed);
        CHECK(contains(of("door").error, "xrCreateSpatialAnchorFB"));
        fake.runtime.set("anchorRefused", 0);
        fake.runtime.set("anchorSaveRefused", 1);
        REQUIRE(ask(Kind::Create, "door"));
        frames(3);
        REQUIRE(ask(Kind::Save, "door"));
        frames(4);
        CHECK(of("door").state == State::Tracked);
        CHECK(of("door").saved.empty());
        CHECK(contains(of("door").error, "xrSaveSpaceFB"));
        session.close();
    }
    SUBCASE("a place that is no number is not taken, and an answer for a replaced anchor is dropped") {
        fake.start(session, options);
        frames(1);
        fake.runtime.set("badAnchor", 1);
        REQUIRE(ask(Kind::Create, "door"));
        REQUIRE(ask(Kind::Create, "door"));  // the first one's answer finds another anchor there
        frames(3);
        CHECK(of("door").state == State::Pending);
        CHECK(fake.runtime.calls("xrCreateSpatialAnchorFB") == 2);
        session.close();
    }
    SUBCASE("a session lost with anchors leaves no handle behind") {
        fake.start(session, options);
        frames(1);
        REQUIRE(ask(Kind::Create, "door"));
        frames(3);
        fake.runtime.act("lossPending", 0);
        session.poll();
        session.close();
    }
    SUBCASE("a headset that keeps no anchors refuses the request") {
        fake.runtime.set("anchors", 0);
        fake.start(session, options);
        frames(1);
        CHECK(!ask(Kind::Create, "door"));
        CHECK(!session.anchors());
        session.close();
    }
    SUBCASE("a game without the setting never asks") {
        options.anchors = false;
        fake.start(session, options);
        frames(1);
        CHECK(!ask(Kind::Create, "door"));
        session.close();
    }
}

TEST_CASE("xr session: the room as XR_EXT_plane_detection reports it") {
    Fake fake;
    fake.runtime.extension("XR_EXT_plane_detection", 1);
    xr::Session session;
    const auto frames = [&](int count) {
        for (int i = 0; i < count; ++i) {
            xr::Frame frame = session.begin_frame();
            REQUIRE(frame);
            REQUIRE(frame.end().ok());
        }
    };
    SUBCASE("asked only when wanted, then about once a second, and forgotten when not wanted any more") {
        fake.start(session);
        frames(3);
        CHECK(fake.runtime.calls("xrCreatePlaneDetectorEXT") == 0);  // nothing asks the player
        CHECK(!session.room());
        session.set_room_wanted(true);
        frames(4);  // asked, pending, done
        const real_room::RoomPtr first = session.room();
        REQUIRE(first);
        REQUIRE(first->pieces.size() == 3);
        const real_room::Piece* floor = first->find("plane-1");
        const real_room::Piece* table = first->find("plane-2");
        const real_room::Piece* wall = first->find("plane-3");
        REQUIRE((floor && table && wall));
        CHECK(floor->label == real_room::Label::Floor);
        CHECK(table->label == real_room::Label::Table);
        CHECK(wall->label == real_room::Label::Wall);
        CHECK(table->size.x == doctest::Approx(1.2f));
        CHECK(table->size.z == doctest::Approx(0.8f));
        CHECK(near(table->position, {0, 0.75f, -0.8f}));
        // The normal is the piece's +Y: up for the flat ones, towards the player for the wall ahead.
        CHECK(near(table->orientation.rotate({0, 1, 0}), {0, 1, 0}));
        CHECK(near(wall->orientation.rotate({0, 1, 0}), {0, 0, 1}));
        REQUIRE(table->polygon.size() == 3);
        CHECK(near({table->polygon[2].x, 0, table->polygon[2].y}, {0, 0, -0.4f}));  // the runtime's +Y is -Z here
        const int asked = fake.runtime.calls("xrBeginPlaneDetectionEXT");
        frames(30);  // a third of a second
        CHECK(fake.runtime.calls("xrBeginPlaneDetectionEXT") == asked);
        fake.runtime.set("tableWidth", 160);
        frames(100);
        CHECK(fake.runtime.calls("xrBeginPlaneDetectionEXT") > asked);
        REQUIRE(session.room()->find("plane-2"));
        CHECK(session.room()->find("plane-2")->size.x == doctest::Approx(1.6f));
        session.set_room_wanted(false);
        frames(1);
        CHECK(!session.room());
        CHECK(fake.runtime.calls("xrDestroyPlaneDetectorEXT") == 1);
        session.close();
    }
    SUBCASE("a player who says no leaves the game without a room, and is not asked again") {
        fake.runtime.set("planesRefused", 1);
        fake.start(session);
        session.set_room_wanted(true);
        frames(10);
        CHECK(!session.room());
        CHECK(fake.runtime.calls("xrCreatePlaneDetectorEXT") == 1);
        CHECK(session.access(xr::Need::Room) == xr::Access::Refused);
        CHECK(session.state() == xr::SessionState::Focused);
        session.close();
    }
    SUBCASE("a headset that lost its place for a moment is asked again") {
        fake.runtime.set("planesNotLocatable", 1);
        fake.start(session);
        session.set_room_wanted(true);
        frames(100);
        CHECK(!session.room());
        CHECK(session.access(xr::Need::Room) != xr::Access::Unavailable);
        CHECK(fake.runtime.calls("xrBeginPlaneDetectionEXT") >= 2);
        fake.runtime.set("planesNotLocatable", 0);
        frames(100);
        CHECK(session.room());
        CHECK(fake.runtime.calls("xrCreatePlaneDetectorEXT") == 1);
        session.close();
    }
    SUBCASE("a system that finds no planes is never asked") {
        fake.runtime.set("planes", 0);
        fake.start(session);
        session.set_room_wanted(true);
        frames(3);
        CHECK(fake.runtime.calls("xrCreatePlaneDetectorEXT") == 0);
        CHECK(session.access(xr::Need::Room) == xr::Access::Unavailable);
        CHECK(session.access(xr::Need::Anchors) == xr::Access::Unavailable);
        session.close();
    }
    SUBCASE("what a runtime claims is checked before anything is made of it") {
        session.set_room_wanted(true);
        fake.runtime.set("badPlane", 1);
        fake.runtime.set("planeVertices", 100000000);
        fake.start(session);
        session.set_room_wanted(true);
        frames(4);
        REQUIRE(session.room());
        CHECK(session.room()->pieces.size() == 2);              // the table with no number is left out
        CHECK(session.room()->pieces[0]->polygon.size() == 4);  // its rectangle, not a claimed outline
        fake.runtime.set("planesReported", 100000000);
        fake.runtime.set("tableWidth", 160);
        frames(100);
        CHECK(session.room()->pieces.size() == 2);  // the last good answer stays
        session.close();
    }
    SUBCASE("closing destroys the detector, and a failing runtime ends the reading quietly") {
        fake.start(session);
        session.set_room_wanted(true);
        frames(4);
        fake.runtime.fail("xrBeginPlaneDetectionEXT", openxr::XR_ERROR_RUNTIME_FAILURE, 0, 1);
        frames(100);
        CHECK(!session.room());
        CHECK(fake.runtime.calls("xrDestroyPlaneDetectorEXT") == 1);
        CHECK(session.state() == xr::SessionState::Focused);
        session.close();
    }
}

TEST_CASE("xr session: the refresh rate and the processor levels asked of the headset") {
    Fake fake;
    xr::SessionOptions options = fake.options();
    xr::Session session;

    SUBCASE("a runtime that has both extensions takes them") {
        fake.runtime.extension("XR_FB_display_refresh_rate", 1);
        fake.runtime.extension("XR_EXT_performance_settings", 1);
        options.refreshRate = 90.0f;
        options.cpuLevel = "sustainedHigh";
        options.gpuLevel = "boost";
        REQUIRE(session.start(options).ok());
        const xr::Info info = session.info();
        CHECK(info.refreshRates == std::vector<float>{72.0f, 90.0f, 120.0f});
        CHECK(info.refreshRate == 90.0f);
        CHECK(info.performanceProblem.empty());
        const std::string history = fake.runtime.history();
        CHECK(history.find("level 1 50\n") != std::string::npos);
        CHECK(history.find("level 2 75\n") != std::string::npos);
    }
    SUBCASE("nothing asked changes nothing, and the display's rates are told") {
        fake.runtime.extension("XR_FB_display_refresh_rate", 1);
        fake.runtime.extension("XR_EXT_performance_settings", 1);
        REQUIRE(session.start(options).ok());
        CHECK(session.info().refreshRate == 72.0f);
        CHECK(fake.runtime.calls("xrRequestDisplayRefreshRateFB") == 0);
        CHECK(fake.runtime.calls("xrPerfSettingsSetPerformanceLevelEXT") == 0);
    }
    SUBCASE("a rate the display has not is said, and the session goes on") {
        fake.runtime.extension("XR_FB_display_refresh_rate", 1);
        options.refreshRate = 144.0f;
        REQUIRE(session.start(options).ok());
        const xr::Info info = session.info();
        CHECK(info.performanceProblem.find("no refresh rate of 144 Hz (it has 72, 90, 120)") != std::string::npos);
        CHECK(fake.runtime.calls("xrRequestDisplayRefreshRateFB") == 0);
    }
    SUBCASE("a runtime without them says which it lacks") {
        options.refreshRate = 90.0f;
        options.gpuLevel = "sustainedLow";
        REQUIRE(session.start(options).ok());
        const std::string problem = session.info().performanceProblem;
        CHECK(problem.find("XR_FB_display_refresh_rate") != std::string::npos);
        CHECK(problem.find("XR_EXT_performance_settings") != std::string::npos);
        CHECK(problem.find("GPU level") != std::string::npos);
        CHECK(problem.find("CPU level") == std::string::npos);
    }
}
